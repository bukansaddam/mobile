import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/auth/data/models/auth_model.dart';
import 'package:akar/features/linmas/activation/data/datasources/activation_pending_report_local_datasource.dart';
import 'package:akar/features/linmas/activation/data/datasources/activation_remote_datasource.dart';
import 'package:akar/features/linmas/activation/data/repositories/activation_repository_impl.dart';
import 'package:akar/features/linmas/activation/domain/entities/activation_activity.dart';
import 'package:akar/features/linmas/activation/domain/entities/activation_run_entity.dart';
import 'package:akar/features/linmas/activation/domain/entities/activation_submission_entity.dart';
import 'package:akar/features/linmas/activation/domain/repositories/activation_repository.dart';
import 'package:akar/features/linmas/activation/domain/usecases/delete_activation_report_usecase.dart';
import 'package:akar/features/linmas/activation/domain/usecases/get_activation_runs_usecase.dart';
import 'package:akar/features/linmas/activation/domain/usecases/get_activation_submissions_usecase.dart';
import 'package:akar/features/linmas/activation/domain/usecases/submit_activation_report_usecase.dart';
import 'package:akar/features/linmas/activation/domain/usecases/update_activation_report_usecase.dart';
import 'package:akar/features/linmas/activation/presentation/bloc/activation_bloc/activation_bloc.dart';
import 'package:akar/features/linmas/activation/presentation/pages/activation_detail_screen.dart';
import 'package:akar/features/linmas/activation/presentation/widgets/add_report_bottom_sheet.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

class _FakeDioAdapter implements HttpClientAdapter {
  _FakeDioAdapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => onFetch(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Map<String, dynamic> body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

class _FakeActivationRepository implements ActivationRepository {
  List<ActivationRunEntity> runsResult = [
    const ActivationRunEntity(
      id: 42,
      title: 'Distribusi Sembako',
      sourceCategory: 'Door to Door',
      status: 'sedang_berjalan',
      targetQuota: 5,
      progressPct: 20,
    ),
  ];

  List<ActivationSubmissionEntity> submissionsResult = const [
    ActivationSubmissionEntity(
      id: 101,
      receiverNik: '3578010101900001',
      receiverName: 'Budi Santoso',
      notes: 'Catatan awal',
      createdAt: '2026-11-30T10:00:00Z',
      attachments: [
        ActivationAttachmentEntity(
          id: 901,
          submissionId: 101,
          fileName: 'foto.webp',
          mimeType: 'image/webp',
          fileUrl: 'https://example.test/files/901.webp',
        ),
      ],
    ),
  ];

  Either<Failure, ActivationSubmissionEntity> updateResult = const Right(
    ActivationSubmissionEntity(
      id: 101,
      receiverNik: '3578010101900002',
      receiverName: 'Budi Updated',
      notes: 'Catatan diperbarui',
      createdAt: '2026-11-30T10:00:00Z',
      attachments: [
        ActivationAttachmentEntity(
          id: 901,
          submissionId: 101,
          fileName: 'foto.webp',
          mimeType: 'image/webp',
          fileUrl: 'https://example.test/files/901.webp',
        ),
      ],
    ),
  );

  Either<Failure, void> deleteResult = const Right(null);

  int getSubmissionsCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;
  int? lastUpdatedParticipantId;
  int? lastUpdatedSubmissionId;
  String? lastUpdatedNotes;
  String? lastUpdatedReceiverNik;
  String? lastUpdatedReceiverName;
  List<File>? lastUpdatedAttachments;
  int? lastDeletedParticipantId;
  int? lastDeletedSubmissionId;
  Completer<void>? updateGate;
  Completer<void>? deleteGate;

  @override
  Future<Either<Failure, List<ActivationRunEntity>>> getActivationRuns({
    int? page,
    int? perPage,
    String? status,
  }) async => Right(runsResult);

  @override
  Future<Either<Failure, List<ActivationSubmissionEntity>>>
  getActivationSubmissions({required String participantId}) async {
    getSubmissionsCalls++;
    return Right(submissionsResult);
  }

  @override
  Future<Either<Failure, ActivationSubmissionEntity>> submitActivationReport({
    required String participantId,
    required List<File> attachments,
    String? notes,
    String? receiverNik,
    String? receiverName,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    return const Right(ActivationSubmissionEntity(id: 999));
  }

  @override
  Future<Either<Failure, ActivationSubmissionEntity>> updateActivationReport({
    required int participantId,
    required int submissionId,
    List<File> attachments = const [],
    String? notes,
    String? receiverNik,
    String? receiverName,
    bool skipMediaPreparation = false,
  }) async {
    updateCalls++;
    lastUpdatedParticipantId = participantId;
    lastUpdatedSubmissionId = submissionId;
    lastUpdatedAttachments = attachments;
    lastUpdatedNotes = notes;
    lastUpdatedReceiverNik = receiverNik;
    lastUpdatedReceiverName = receiverName;
    if (updateGate != null) {
      await updateGate!.future;
    }
    return updateResult;
  }

  @override
  Future<Either<Failure, void>> deleteActivationReport({
    required int participantId,
    required int submissionId,
  }) async {
    deleteCalls++;
    lastDeletedParticipantId = participantId;
    lastDeletedSubmissionId = submissionId;
    if (deleteGate != null) {
      await deleteGate!.future;
    }
    return deleteResult;
  }
}

class _FakeAuthLocalDatasource extends Fake implements AuthLocalDatasource {
  @override
  Future<UserModel?> getUser() async => const UserModel(id: 250420);
}

class _StubActivationBloc extends Fake implements ActivationBloc {
  _StubActivationBloc(this._state);

  final ActivationState _state;
  final List<ActivationEvent> addedEvents = [];

  @override
  ActivationState get state => _state;

  @override
  Stream<ActivationState> get stream => const Stream.empty();

  @override
  void add(ActivationEvent event) {
    addedEvents.add(event);
  }
}

Widget _wrapWithApp(Widget child) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: child,
  );
}

ActivationActivity _sampleActivity({
  String id = '42',
  ActivationStatus status = ActivationStatus.sedangBerjalan,
  ActivationCategory category = ActivationCategory.doorToDoor,
  List<ActivationReport> reports = const [],
}) {
  return ActivationActivity(
    id: id,
    title: 'Distribusi Bantuan',
    category: category,
    location: 'Kelurahan Sukamaju',
    address: 'Jl. Merdeka No. 1',
    ownerName: 'Pak RT',
    status: status,
    startDate: DateTime(2026, 11, 1),
    endDate: DateTime(2026, 12, 1),
    completedSteps: 1,
    totalSteps: 5,
    reports: reports,
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  group('ActivationRemoteDatasource edit & delete', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('activation_ds_test_');
    });

    tearDown(() async {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'updateActivationReport sends PATCH JSON without files[] when attachments empty',
      () async {
        RequestOptions? captured;
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
        dio.httpClientAdapter = _FakeDioAdapter((options) async {
          captured = options;
          return _jsonResponse({
            'success': true,
            'data': {
              'id': 101,
              'receiver_nik': '3578010101900002',
              'receiver_name': 'Siti Aminah',
              'notes': 'Diperbarui tanpa foto',
              'attachments': [
                {
                  'id': 901,
                  'submission_id': 101,
                  'mime_type': 'image/webp',
                  'file_url': '/api/activations/attachments/901/file',
                },
              ],
            },
          });
        });

        final datasource = ActivationRemoteDatasourceImpl(dio: dio);
        final result = await datasource.updateActivationReport(
          participantId: 42,
          submissionId: 101,
          notes: 'Diperbarui tanpa foto',
          receiverNik: '3578010101900002',
          receiverName: 'Siti Aminah',
        );

        expect(captured?.method, 'PATCH');
        expect(
          captured?.path,
          ApiConstants.participantSubmissionDetail(42, 101),
        );
        expect(captured?.data, isA<Map<String, dynamic>>());
        final body = captured!.data as Map<String, dynamic>;
        expect(body.containsKey('files[]'), isFalse);
        expect(body['notes'], 'Diperbarui tanpa foto');
        expect(body['receiver_nik'], '3578010101900002');
        expect(body['receiver_name'], 'Siti Aminah');
        expect(result.success, isTrue);
        expect(result.data?.id, 101);
        expect(result.data?.notes, 'Diperbarui tanpa foto');
        expect(
          result.data?.attachments.single.fileUrl,
          contains('/api/activations/attachments/901/file'),
        );
      },
    );

    test(
      'updateActivationReport sends PATCH FormData with files[] when attachments non-empty',
      () async {
        RequestOptions? captured;
        final photo = File('${tempDir.path}/baru.jpg')
          ..writeAsBytesSync([1, 2, 3, 4]);

        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
        dio.httpClientAdapter = _FakeDioAdapter((options) async {
          captured = options;
          return _jsonResponse({
            'success': true,
            'data': {
              'id': 101,
              'notes': 'Dengan foto baru',
              'attachments': [],
            },
          });
        });

        final datasource = ActivationRemoteDatasourceImpl(dio: dio);
        await datasource.updateActivationReport(
          participantId: 42,
          submissionId: 101,
          attachments: [photo],
          notes: 'Dengan foto baru',
          skipMediaPreparation: true,
        );

        expect(captured?.method, 'PATCH');
        expect(
          captured?.path,
          ApiConstants.participantSubmissionDetail(42, 101),
        );
        expect(captured?.data, isA<FormData>());
        final formData = captured!.data as FormData;
        expect(
          formData.files.any((entry) => entry.key == 'files[]'),
          isTrue,
        );
        expect(
          formData.fields.any(
            (entry) => entry.key == 'notes' && entry.value == 'Dengan foto baru',
          ),
          isTrue,
        );
      },
    );

    test(
      'deleteActivationReport sends DELETE and throws classified exceptions on 403/409/422',
      () async {
        RequestOptions? captured;
        var statusCode = 200;
        var responseBody = <String, dynamic>{
          'success': true,
          'message': 'Deleted',
        };

        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
        dio.httpClientAdapter = _FakeDioAdapter((options) async {
          captured = options;
          return _jsonResponse(responseBody, statusCode: statusCode);
        });

        final datasource = ActivationRemoteDatasourceImpl(dio: dio);
        await datasource.deleteActivationReport(
          participantId: 42,
          submissionId: 101,
        );

        expect(captured?.method, 'DELETE');
        expect(
          captured?.path,
          ApiConstants.participantSubmissionDetail(42, 101),
        );

        statusCode = 403;
        responseBody = {
          'success': false,
          'message': 'Anda tidak diizinkan menghapus laporan ini',
        };
        await expectLater(
          datasource.deleteActivationReport(participantId: 42, submissionId: 101),
          throwsA(
            isA<UnauthorizedException>().having(
              (e) => e.message,
              'message',
              contains('Anda tidak diizinkan menghapus laporan ini'),
            ),
          ),
        );

        statusCode = 409;
        responseBody = {
          'success': false,
          'message': 'Penugasan sudah selesai',
        };
        await expectLater(
          datasource.deleteActivationReport(participantId: 42, submissionId: 101),
          throwsA(
            isA<ServerException>()
                .having((e) => e.statusCode, 'statusCode', 409)
                .having((e) => e.message, 'message', contains('Penugasan sudah selesai')),
          ),
        );

        statusCode = 422;
        responseBody = {
          'success': false,
          'message': 'Validasi gagal',
        };
        await expectLater(
          datasource.deleteActivationReport(participantId: 42, submissionId: 101),
          throwsA(
            isA<ValidationException>().having(
              (e) => e.message,
              'message',
              contains('Validasi gagal'),
            ),
          ),
        );
      },
    );

    test(
      'ActivationRepositoryImpl maps update & delete errors to Failure',
      () async {
        var statusCode = 403;
        var message = 'Tidak diizinkan';
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
        dio.httpClientAdapter = _FakeDioAdapter((_) async {
          return _jsonResponse(
            {'success': false, 'message': message},
            statusCode: statusCode,
          );
        });
        final repo = ActivationRepositoryImpl(
          remoteDatasource: ActivationRemoteDatasourceImpl(dio: dio),
        );

        final delete403 = await repo.deleteActivationReport(
          participantId: 42,
          submissionId: 101,
        );
        expect(delete403.isLeft, isTrue);
        expect(delete403.left.statusCode, 403);
        expect(delete403.left.message, 'Tidak diizinkan');

        statusCode = 422;
        message = 'Catatan wajib diisi';
        final update422 = await repo.updateActivationReport(
          participantId: 42,
          submissionId: 101,
          notes: '',
        );
        expect(update422.left, isA<ValidationFailure>());
        expect(update422.left.message, 'Catatan wajib diisi');
      },
    );
  });

  group('ActivationBloc update & delete submissions', () {
    late Directory tempDir;
    late _FakeActivationRepository repository;
    late ActivationPendingReportLocalDatasource pendingStore;
    late ActivationBloc bloc;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('activation_bloc_ed_');
      repository = _FakeActivationRepository();
      pendingStore = ActivationPendingReportLocalDatasource(
        rootDirectory: () async => tempDir,
      );
      bloc = ActivationBloc(
        getActivationRunsUsecase: GetActivationRunsUsecase(repository),
        getActivationSubmissionsUsecase: GetActivationSubmissionsUsecase(
          repository,
        ),
        submitActivationReportUsecase: SubmitActivationReportUsecase(repository),
        updateActivationReportUsecase: UpdateActivationReportUsecase(repository),
        deleteActivationReportUsecase: DeleteActivationReportUsecase(repository),
        pendingReportStore: pendingStore,
        authLocalDatasource: _FakeAuthLocalDatasource(),
      );

      await bloc.stream
          .firstWhere((state) => !state.isLoading)
          .timeout(const Duration(seconds: 5));

      bloc.add(const LoadActivationSubmissionsEvent(participantId: '42'));
      await bloc.stream
          .firstWhere(
            (state) =>
                !state.isLoadingSubmissions &&
                (state.getActivityById('42')?.reports.isNotEmpty ?? false),
          )
          .timeout(const Duration(seconds: 5));
    });

    tearDown(() async {
      await bloc.close();
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'UpdateActivationSubmissionApiEvent reloads submissions on success and drops rapid duplicates',
      () async {
        final gate = Completer<void>();
        repository.updateGate = gate;
        repository.submissionsResult = const [
          ActivationSubmissionEntity(
            id: 101,
            receiverNik: '3578010101900002',
            receiverName: 'Budi Updated',
            notes: 'Catatan diperbarui',
            createdAt: '2026-11-30T10:00:00Z',
            attachments: [
              ActivationAttachmentEntity(
                id: 901,
                submissionId: 101,
                mimeType: 'image/webp',
                fileUrl: 'https://example.test/files/901.webp',
              ),
            ],
          ),
        ];

        final callsBefore = repository.getSubmissionsCalls;
        var successCount = 0;

        bloc.add(
          UpdateActivationSubmissionApiEvent(
            participantId: 42,
            submissionId: 101,
            notes: 'Catatan diperbarui',
            receiverNik: '3578010101900002',
            receiverName: 'Budi Updated',
            onSuccess: () => successCount++,
          ),
        );
        bloc.add(
          UpdateActivationSubmissionApiEvent(
            participantId: 42,
            submissionId: 101,
            notes: 'Duplikat 1',
            onSuccess: () => successCount++,
          ),
        );
        await pumpEventQueue();
        bloc.add(
          UpdateActivationSubmissionApiEvent(
            participantId: 42,
            submissionId: 101,
            notes: 'Duplikat 2',
            onSuccess: () => successCount++,
          ),
        );
        await pumpEventQueue();

        expect(repository.updateCalls, 1);
        expect(bloc.state.isMutatingSubmission, isTrue);

        gate.complete();
        await bloc.stream
            .firstWhere((state) => !state.isMutatingSubmission)
            .timeout(const Duration(seconds: 5));

        expect(repository.updateCalls, 1);
        expect(successCount, 1);
        expect(repository.getSubmissionsCalls, callsBefore + 1);
        expect(
          bloc.state.getActivityById('42')?.reports.single.notes,
          'Catatan diperbarui',
        );
        expect(
          bloc.state.submissionsForParticipant('42').single.receiverName,
          'Budi Updated',
        );

        // Post-gate dispatch runs normally.
        repository.updateGate = null;
        bloc.add(
          const UpdateActivationSubmissionApiEvent(
            participantId: 42,
            submissionId: 101,
            notes: 'Update kedua',
          ),
        );
        await bloc.stream
            .firstWhere((state) => state.isMutatingSubmission)
            .timeout(const Duration(seconds: 5));
        await bloc.stream
            .firstWhere((state) => !state.isMutatingSubmission)
            .timeout(const Duration(seconds: 5));
        expect(repository.updateCalls, 2);
      },
    );

    test(
      'UpdateActivationSubmissionApiEvent surfaces error without corrupting list on failure',
      () async {
        repository.updateResult = const Left(
          ValidationFailure('NIK penerima tidak valid'),
        );
        String? callbackError;

        bloc.add(
          UpdateActivationSubmissionApiEvent(
            participantId: 42,
            submissionId: 101,
            notes: 'Gagal',
            onError: (msg) => callbackError = msg,
          ),
        );

        await bloc.stream
            .firstWhere(
              (state) =>
                  !state.isMutatingSubmission &&
                  state.submissionActionError != null,
            )
            .timeout(const Duration(seconds: 5));

        expect(callbackError, 'NIK penerima tidak valid');
        expect(bloc.state.submissionActionError, 'NIK penerima tidak valid');
        expect(
          bloc.state.getActivityById('42')?.reports.single.notes,
          'Catatan awal',
        );
        expect(bloc.state.submissionsForParticipant('42'), hasLength(1));
      },
    );

    test(
      'DeleteActivationSubmissionApiEvent reloads submissions on success and drops rapid duplicates',
      () async {
        final gate = Completer<void>();
        repository.deleteGate = gate;
        repository.submissionsResult = const [];
        final callsBefore = repository.getSubmissionsCalls;
        var successCount = 0;

        bloc.add(
          DeleteActivationSubmissionApiEvent(
            participantId: 42,
            submissionId: 101,
            onSuccess: () => successCount++,
          ),
        );
        bloc.add(
          DeleteActivationSubmissionApiEvent(
            participantId: 42,
            submissionId: 101,
            onSuccess: () => successCount++,
          ),
        );
        await pumpEventQueue();
        bloc.add(
          DeleteActivationSubmissionApiEvent(
            participantId: 42,
            submissionId: 101,
            onSuccess: () => successCount++,
          ),
        );
        await pumpEventQueue();

        expect(repository.deleteCalls, 1);
        expect(bloc.state.isMutatingSubmission, isTrue);

        gate.complete();
        await bloc.stream
            .firstWhere((state) => !state.isMutatingSubmission)
            .timeout(const Duration(seconds: 5));

        expect(repository.deleteCalls, 1);
        expect(successCount, 1);
        expect(repository.getSubmissionsCalls, callsBefore + 1);
        expect(bloc.state.getActivityById('42')?.reports, isEmpty);
        expect(bloc.state.submissionsForParticipant('42'), isEmpty);

        // Post-gate dispatch runs normally.
        repository.deleteGate = null;
        bloc.add(
          const DeleteActivationSubmissionApiEvent(
            participantId: 42,
            submissionId: 101,
          ),
        );
        await bloc.stream
            .firstWhere((state) => state.isMutatingSubmission)
            .timeout(const Duration(seconds: 5));
        await bloc.stream
            .firstWhere((state) => !state.isMutatingSubmission)
            .timeout(const Duration(seconds: 5));
        expect(repository.deleteCalls, 2);
      },
    );

    test(
      'DeleteActivationSubmissionApiEvent surfaces error without corrupting list on failure',
      () async {
        repository.deleteResult = const Left(
          ServerFailure('Penugasan sudah selesai', statusCode: 409),
        );
        String? callbackError;

        bloc.add(
          DeleteActivationSubmissionApiEvent(
            participantId: 42,
            submissionId: 101,
            onError: (msg) => callbackError = msg,
          ),
        );

        await bloc.stream
            .firstWhere(
              (state) =>
                  !state.isMutatingSubmission &&
                  state.submissionActionError != null,
            )
            .timeout(const Duration(seconds: 5));

        expect(callbackError, 'Penugasan sudah selesai');
        expect(bloc.state.submissionActionError, 'Penugasan sudah selesai');
        expect(bloc.state.getActivityById('42')?.reports, hasLength(1));
        expect(bloc.state.submissionsForParticipant('42'), hasLength(1));
      },
    );
  });

  group('ActivationDetailScreen & AddReportBottomSheet widgets', () {
    final sampleReport = ActivationReport(
      id: '101',
      photoUrls: const ['https://example.test/files/901.webp'],
      submittedAt: DateTime(2026, 11, 30, 10, 0),
      latitude: 0,
      longitude: 0,
      notes: 'Catatan awal',
      recipientName: 'Budi Santoso',
      recipientNik: '3578010101900001',
    );

    const sampleSubmission = ActivationSubmissionEntity(
      id: 101,
      receiverNik: '3578010101900001',
      receiverName: 'Budi Santoso',
      notes: 'Catatan awal',
      createdAt: '2026-11-30T10:00:00Z',
      attachments: [
        ActivationAttachmentEntity(
          id: 901,
          submissionId: 101,
          fileName: 'foto.webp',
          mimeType: 'image/webp',
          fileUrl: 'https://example.test/files/901.webp',
        ),
      ],
    );

    testWidgets(
      'shows Edit & Hapus actions on synced cards when sedangBerjalan/terjadwal and confirms delete',
      (tester) async {
        for (final status in [
          ActivationStatus.sedangBerjalan,
          ActivationStatus.terjadwal,
        ]) {
          final activity = _sampleActivity(
            status: status,
            reports: [sampleReport],
          );
          final bloc = _StubActivationBloc(
            ActivationState(
              activities: [activity],
              submissionsByParticipant: const {
                '42': [sampleSubmission],
              },
            ),
          );

          await tester.pumpWidget(
            BlocProvider<ActivationBloc>.value(
              value: bloc,
              child: _wrapWithApp(const ActivationDetailScreen(activityId: '42')),
            ),
          );
          await tester.pump();

          final editFinder = find.byTooltip('Edit');
          final deleteFinder = find.byTooltip('Hapus');
          expect(editFinder, findsOneWidget);
          expect(deleteFinder, findsOneWidget);

          final editSize = tester.getSize(editFinder);
          final deleteSize = tester.getSize(deleteFinder);
          expect(editSize.width, greaterThanOrEqualTo(48));
          expect(editSize.height, greaterThanOrEqualTo(48));
          expect(deleteSize.width, greaterThanOrEqualTo(48));
          expect(deleteSize.height, greaterThanOrEqualTo(48));

          if (status == ActivationStatus.sedangBerjalan) {
            await tester.ensureVisible(deleteFinder);
            await tester.tap(deleteFinder);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 350));

            expect(find.text('Hapus laporan?'), findsOneWidget);
            await tester.tap(find.text('Hapus').last);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 350));

            expect(
              bloc.addedEvents.whereType<DeleteActivationSubmissionApiEvent>(),
              hasLength(1),
            );
            final deletedEvent = bloc.addedEvents
                .whereType<DeleteActivationSubmissionApiEvent>()
                .single;
            expect(deletedEvent.participantId, 42);
            expect(deletedEvent.submissionId, 101);
          }

          if (status == ActivationStatus.terjadwal) {
            await tester.ensureVisible(editFinder);
            await tester.tap(editFinder);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 350));

            expect(find.text('Edit Laporan Penyerahan'), findsOneWidget);
            expect(find.text('Simpan Perubahan'), findsOneWidget);
          }
        }
      },
    );

    testWidgets(
      'hides Edit & Hapus actions when activity status is selesai or dibatalkan',
      (tester) async {
        for (final status in [
          ActivationStatus.selesai,
          ActivationStatus.dibatalkan,
        ]) {
          final activity = _sampleActivity(
            status: status,
            reports: [sampleReport],
          );
          final bloc = _StubActivationBloc(
            ActivationState(
              activities: [activity],
              submissionsByParticipant: const {
                '42': [sampleSubmission],
              },
            ),
          );

          await tester.pumpWidget(
            BlocProvider<ActivationBloc>.value(
              value: bloc,
              child: _wrapWithApp(const ActivationDetailScreen(activityId: '42')),
            ),
          );
          await tester.pump();

          expect(find.byTooltip('Edit'), findsNothing);
          expect(find.byTooltip('Hapus'), findsNothing);
        }
      },
    );

    testWidgets(
      'AddReportBottomSheet edit mode prefills fields, shows existing attachments, and submits without new files',
      (tester) async {
        final activity = _sampleActivity(
          status: ActivationStatus.sedangBerjalan,
          category: ActivationCategory.doorToDoor,
        );
        final bloc = _StubActivationBloc(
          ActivationState(activities: [activity]),
        );

        await tester.pumpWidget(
          BlocProvider<ActivationBloc>.value(
            value: bloc,
            child: _wrapWithApp(
              Scaffold(
                body: AddReportBottomSheet(
                  activity: activity,
                  initialSubmission: sampleSubmission,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Budi Santoso'), findsOneWidget);
        expect(find.text('3578010101900001'), findsOneWidget);
        expect(find.text('Catatan awal'), findsOneWidget);
        expect(find.textContaining('1/5 Lampiran'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Catatan awal'),
          'Catatan baru edit',
        );
        await tester.pump();

        final submitButton = find.text('Simpan Perubahan');
        expect(submitButton, findsOneWidget);
        await tester.ensureVisible(submitButton);
        await tester.tap(submitButton);
        await tester.pump();

        final updateEvents = bloc.addedEvents
            .whereType<UpdateActivationSubmissionApiEvent>()
            .toList();
        expect(updateEvents, hasLength(1));
        expect(updateEvents.single.participantId, 42);
        expect(updateEvents.single.submissionId, 101);
        expect(updateEvents.single.attachments, isEmpty);
        expect(updateEvents.single.notes, 'Catatan baru edit');
        expect(updateEvents.single.receiverName, 'Budi Santoso');
        expect(updateEvents.single.receiverNik, '3578010101900001');
      },
    );
  });
}
