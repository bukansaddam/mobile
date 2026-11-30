import 'dart:async';
import 'dart:io';

import 'package:akar/core/di/injection_container.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/features/masyarakat/complaint/data/datasources/complaint_remote_datasource.dart';
import 'package:akar/features/masyarakat/complaint/data/models/complaint_report_model.dart';
import 'package:akar/features/masyarakat/complaint/data/repositories/complaint_repository_impl.dart';
import 'package:akar/features/masyarakat/complaint/domain/entities/complaint_category_option.dart';
import 'package:akar/features/masyarakat/complaint/domain/entities/complaint_report_entity.dart';
import 'package:akar/features/masyarakat/complaint/domain/repositories/complaint_repository.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/create_complaint_usecase.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/update_complaint_usecase.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/create_complaint_bloc/create_complaint_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/models/complaint_item.dart';
import 'package:akar/features/masyarakat/complaint/presentation/pages/create_complaint_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeRepository implements ComplaintRepository {
  Either<Failure, ComplaintReportEntity> result = const Right(
    ComplaintReportEntity(id: '9', status: 'received'),
  );
  int calls = 0;
  int updateCalls = 0;
  String? lastUpdatedId;
  String? lastUpdatedTitle;
  String? lastUpdatedDescription;
  String? lastUpdatedAddress;
  double? lastUpdatedLatitude;
  double? lastUpdatedLongitude;
  List<File>? lastUpdatedAttachments;
  String? lastUpdatedCategory;
  int? lastUpdatedCategoryId;
  bool? lastUpdatedIsInsidentil;
  Completer<void>? updateGate;
  void Function({String? category, int? categoryId, bool? isInsidentil})?
  createComplaintCallback;

  @override
  Future<Either<Failure, ComplaintPaginatedEntity>> getMyComplaints({
    int page = 1,
    int perPage = 15,
    bool isInsidentil = false,
    String? status,
    String? category,
  }) async {
    return const Right(ComplaintPaginatedEntity());
  }

  @override
  Future<Either<Failure, List<ComplaintCategoryOption>>>
  getIncidentCategories() async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, ComplaintPaginatedEntity>> getPublicComplaints({
    int page = 1,
    int perPage = 15,
    String? status,
    String? category,
    String? query,
  }) async {
    return const Right(ComplaintPaginatedEntity());
  }

  @override
  Future<Either<Failure, ComplaintReportEntity>> getComplaintDetail(
    String id,
  ) async {
    return const Right(ComplaintReportEntity(id: '9'));
  }

  @override
  Future<Either<Failure, ComplaintReportEntity>> createComplaint({
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required List<File> attachments,
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    calls++;
    createComplaintCallback?.call(
      category: category,
      categoryId: categoryId,
      isInsidentil: isInsidentil,
    );
    return result;
  }

  @override
  Future<Either<Failure, ComplaintReportEntity>> updateComplaint({
    required String id,
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    List<File> attachments = const [],
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    bool skipMediaPreparation = false,
  }) async {
    updateCalls++;
    lastUpdatedId = id;
    lastUpdatedTitle = title;
    lastUpdatedDescription = description;
    lastUpdatedAddress = address;
    lastUpdatedLatitude = latitude;
    lastUpdatedLongitude = longitude;
    lastUpdatedAttachments = attachments;
    lastUpdatedCategory = category;
    lastUpdatedCategoryId = categoryId;
    lastUpdatedIsInsidentil = isInsidentil;
    if (updateGate != null) {
      await updateGate!.future;
    }
    return result;
  }

  @override
  Future<Either<Failure, void>> deleteComplaint({
    required String id,
    bool isInsidentil = false,
  }) async {
    return const Right(null);
  }
}

class _ThrowingDatasource implements ComplaintRemoteDatasource {
  @override
  Future<ComplaintReportModel> createComplaint({
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required List<File> attachments,
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    throw const FileSecurityException('Berkas tidak valid');
  }

  @override
  Future<ComplaintPaginatedModel> getMyComplaints({
    int page = 1,
    int perPage = 15,
    bool isInsidentil = false,
    String? status,
    String? category,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<List<ComplaintCategoryOption>> getIncidentCategories() {
    throw UnimplementedError();
  }

  @override
  Future<ComplaintPaginatedModel> getPublicComplaints({
    int page = 1,
    int perPage = 15,
    String? status,
    String? category,
    String? query,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<ComplaintReportDetailModel> getComplaintDetail(String id) {
    throw UnimplementedError();
  }

  @override
  Future<ComplaintReportModel> updateComplaint({
    required String id,
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    List<File> attachments = const [],
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    bool skipMediaPreparation = false,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteComplaint({
    required String id,
    bool isInsidentil = false,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  late _FakeRepository repository;
  late CreateComplaintBloc bloc;

  setUp(() {
    repository = _FakeRepository();
    bloc = CreateComplaintBloc(
      createComplaint: CreateComplaintUsecase(repository),
      updateComplaint: UpdateComplaintUsecase(repository),
    );
  });

  tearDown(() => bloc.close());

  SubmitComplaintEvent event() => const SubmitComplaintEvent(
    title: 'Jalan rusak',
    description: 'Jalan berlubang di depan sekolah',
    address: 'Jl. Merdeka No. 1',
    latitude: -6.2,
    longitude: 106.8,
    attachments: [],
  );

  test('pengaduan terkirim memancarkan success dengan data server', () async {
    bloc.add(event());

    final state = await bloc.stream.firstWhere(
      (state) => state is CreateComplaintSuccess,
    );
    expect((state as CreateComplaintSuccess).report.id, '9');
    expect(repository.calls, 1);
  });

  test('pengaduan insidentil meneruskan category dan flag isInsidentil ke repository', () async {
    String? passedCategory;
    int? passedCategoryId;
    bool? passedIsInsidentil;
    repository.createComplaintCallback =
        ({category, categoryId, isInsidentil}) {
          passedCategory = category;
          passedCategoryId = categoryId;
          passedIsInsidentil = isInsidentil;
        };

    bloc.add(
      const SubmitComplaintEvent(
        title: 'Pohon tumbang',
        description: 'Menutup jalan utama setelah badai',
        address: 'Jl. Sudirman No. 10',
        latitude: -6.21,
        longitude: 106.82,
        attachments: [],
        category: 'Bencana Alam',
        categoryId: 6,
        isInsidentil: true,
      ),
    );

    await bloc.stream.firstWhere((state) => state is CreateComplaintSuccess);
    expect(passedCategory, 'Bencana Alam');
    expect(passedCategoryId, 6);
    expect(passedIsInsidentil, isTrue);
  });

  test('kegagalan server memancarkan failure dan pesannya', () async {
    repository.result = const Left(ServerFailure('Server sedang sibuk'));
    bloc.add(event());

    final state = await bloc.stream.firstWhere(
      (state) => state is CreateComplaintFailure,
    );
    expect((state as CreateComplaintFailure).message, 'Server sedang sibuk');
  });

  test('model membaca response kosong tanpa error', () {
    final model = ComplaintReportModel.fromJson(const {});
    expect(model.id, isNull);
    expect(model.ticketNumber, '');
    expect(model.reportedAt, isNull);
  });

  test('model membaca response 201 tanpa wrapper data', () {
    final model = ComplaintReportModel.fromJson(const {
      'id': 1251,
      'ticketNumber': 'PGD-2026-01251',
      'message': 'Laporan berhasil dibuat.',
      'success': true,
    });

    expect(model.id, 1251);
    expect(model.ticketNumber, 'PGD-2026-01251');
  });

  test('berkas tidak valid dipetakan menjadi ValidationFailure', () async {
    final repository = ComplaintRepositoryImpl(
      remoteDatasource: _ThrowingDatasource(),
    );

    final result = await repository.createComplaint(
      title: 'Jalan rusak',
      description: 'Jalan berlubang',
      address: 'Jl. Merdeka No. 1',
      latitude: -6.2,
      longitude: 106.8,
      attachments: const [],
    );

    expect(result.left, isA<ValidationFailure>());
    expect(result.left.message, 'Berkas tidak valid');
  });

  group('UpdateComplaintEvent', () {
    test(
      'mengirim UpdateComplaintEvent memancarkan submitting -> success dan guard double tap',
      () async {
        final gate = Completer<void>();
        repository.updateGate = gate;

        final emitted = <CreateComplaintState>[];
        final sub = bloc.stream.listen(emitted.add);
        addTearDown(sub.cancel);

        const updateEvent = UpdateComplaintEvent(
          id: '1256',
          title: 'Jalan berlubang diperbarui',
          description: 'Sudah makin lebar di depan sekolah',
          address: 'Jl. Merdeka No. 2',
          latitude: -6.21,
          longitude: 106.82,
          category: 'Lingkungan',
          categoryId: 4,
          isInsidentil: true,
        );

        bloc.add(updateEvent);
        bloc.add(updateEvent);
        await pumpEventQueue();

        expect(repository.updateCalls, 1);

        gate.complete();
        await expectLater(
          bloc.stream,
          emitsThrough(isA<CreateComplaintSuccess>()),
        );
        await pumpEventQueue();

        expect(repository.updateCalls, 1);
        expect(repository.lastUpdatedId, '1256');
        expect(repository.lastUpdatedIsInsidentil, isTrue);
        expect(repository.lastUpdatedCategoryId, 4);
        expect(emitted.whereType<CreateComplaintSubmitting>().length, 1);
        expect(emitted.whereType<CreateComplaintSuccess>().length, 1);
      },
    );

    test(
      'kegagalan update memancarkan failure tanpa antre offline',
      () async {
        repository.result = const Left(
          ServerFailure('Laporan sudah diverifikasi', statusCode: 409),
        );

        bloc.add(
          const UpdateComplaintEvent(
            id: '1256',
            title: 'Judul baru',
            description: 'Deskripsi baru minimal 10 karakter',
            address: 'Jl. Merdeka',
            latitude: -6.2,
            longitude: 106.8,
          ),
        );

        final state = await bloc.stream.firstWhere(
          (s) => s is CreateComplaintFailure,
        );
        expect(
          (state as CreateComplaintFailure).message,
          'Laporan sudah diverifikasi',
        );
      },
    );
  });

  group('CreateComplaintPage edit mode', () {
    testWidgets(
      'mengisi field awal, menampilkan preview lampiran lama, dan mengirim tanpa foto baru',
      (tester) async {
        final fakeRepo = _FakeRepository()
          ..result = const Right(
            ComplaintReportEntity(
              id: '55',
              ticketNumber: 'PGD-2026-00055',
              title: 'Saluran Air Tersumbat Update',
              status: 'pending',
            ),
          );

        if (sl.isRegistered<CreateComplaintBloc>()) {
          sl.unregister<CreateComplaintBloc>();
        }
        sl.registerFactory<CreateComplaintBloc>(
          () => CreateComplaintBloc(
            createComplaint: CreateComplaintUsecase(fakeRepo),
            updateComplaint: UpdateComplaintUsecase(fakeRepo),
          ),
        );
        addTearDown(() {
          if (sl.isRegistered<CreateComplaintBloc>()) {
            sl.unregister<CreateComplaintBloc>();
          }
        });

        final initialItem = ComplaintItem(
          id: 'PGD-2026-00055',
          reportId: '55',
          title: 'Saluran Air Tersumbat',
          category: 'Lingkungan',
          dateTime: DateTime(2026, 11, 20, 8, 30),
          description: 'Air meluap ke jalan setiap hujan turun.',
          location: 'Jl. Kenanga No. 12',
          latitude: -6.225,
          longitude: 106.845,
          attachments: const [
            'https://example.test/media/foto1.webp',
            'https://example.test/media/video1.mp4',
          ],
          videoUrls: const {'https://example.test/media/video1.mp4'},
          status: ComplaintStatus.pending,
          statusCode: 'pending',
          statusHistory: const [],
          icon: Icons.park_rounded,
        );

        bool? poppedResult;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    poppedResult = await CreateComplaintPage.show(
                      context,
                      initialItem: initialItem,
                    );
                  },
                  child: const Text('Buka Edit'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Buka Edit'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('Ubah Pengaduan'), findsOneWidget);
        expect(find.text('Saluran Air Tersumbat'), findsOneWidget);
        expect(
          find.text('Air meluap ke jalan setiap hujan turun.'),
          findsOneWidget,
        );
        expect(find.text('Jl. Kenanga No. 12'), findsOneWidget);
        expect(find.text('Video'), findsWidgets);
        expect(find.text('SIMPAN PERUBAHAN'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Saluran Air Tersumbat'),
          'Saluran Air Tersumbat Update',
        );
        await tester.tap(find.text('SIMPAN PERUBAHAN'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(fakeRepo.updateCalls, 1);
        expect(fakeRepo.lastUpdatedId, '55');
        expect(fakeRepo.lastUpdatedTitle, 'Saluran Air Tersumbat Update');
        expect(fakeRepo.lastUpdatedLatitude, -6.225);
        expect(fakeRepo.lastUpdatedLongitude, 106.845);
        expect(fakeRepo.lastUpdatedAttachments, isEmpty);
        expect(fakeRepo.lastUpdatedIsInsidentil, isFalse);
        expect(find.text('Pengaduan Diperbarui!'), findsOneWidget);

        await tester.tap(find.text('Selesai'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(poppedResult, isTrue);
      },
    );

    testWidgets(
      'edit mode laporan insidentil mengisi kategori dan meneruskan isInsidentil true',
      (tester) async {
        final fakeRepo = _FakeRepository()
          ..result = const Right(
            ComplaintReportEntity(
              id: '77',
              ticketNumber: 'INC-2026-00077',
              title: 'Pohon Tumbang Update',
              status: 'pending',
            ),
          );

        if (sl.isRegistered<CreateComplaintBloc>()) {
          sl.unregister<CreateComplaintBloc>();
        }
        sl.registerFactory<CreateComplaintBloc>(
          () => CreateComplaintBloc(
            createComplaint: CreateComplaintUsecase(fakeRepo),
            updateComplaint: UpdateComplaintUsecase(fakeRepo),
          ),
        );
        addTearDown(() {
          if (sl.isRegistered<CreateComplaintBloc>()) {
            sl.unregister<CreateComplaintBloc>();
          }
        });

        final initialItem = ComplaintItem(
          id: 'INC-2026-00077',
          reportId: '77',
          title: 'Pohon Tumbang',
          category: 'Bencana Alam',
          dateTime: DateTime(2026, 11, 20, 8, 30),
          description: 'Menutup separuh badan jalan utama.',
          location: 'Jl. Diponegoro No. 4',
          latitude: -6.21,
          longitude: 106.82,
          attachments: const [],
          status: ComplaintStatus.pending,
          statusCode: 'pending',
          statusHistory: const [],
          icon: Icons.warning_amber_rounded,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: CreateComplaintPage(
              isInsidentil: true,
              initialItem: initialItem,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('Ubah Laporan Insidentil'), findsOneWidget);
        expect(find.text('Bencana Alam'), findsOneWidget);

        await tester.tap(find.text('SIMPAN PERUBAHAN'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        expect(fakeRepo.updateCalls, 1);
        expect(fakeRepo.lastUpdatedId, '77');
        expect(fakeRepo.lastUpdatedIsInsidentil, isTrue);
        expect(fakeRepo.lastUpdatedCategoryId, 6);
        expect(find.text('Laporan Insidentil Diperbarui!'), findsOneWidget);
      },
    );
  });
}
