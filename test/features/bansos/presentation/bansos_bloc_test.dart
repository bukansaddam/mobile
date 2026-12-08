import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/core/offline/offline_sync_coordinator.dart';
import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';
import 'package:akar/features/bansos/domain/repositories/bansos_repository.dart';
import 'package:akar/features/bansos/domain/usecases/bansos_usecases.dart';
import 'package:akar/features/bansos/presentation/bloc/bansos_bloc/bansos_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBansosRepository implements BansosRepository {
  Either<Failure, BansosPaginatedProgramsEntity> programsResult =
      const Right(
        BansosPaginatedProgramsEntity(
          items: [
            BansosProgramEntity(
              id: 101,
              title: 'Paket Sembako Tahap 1',
              category: 'Sembako',
              description: 'Desc',
              organizer: 'Kel. Sukajadi',
              region: 'Kel. Sukajadi',
              status: BansosProgramStatus.active,
              myReceiptStatus: BansosReceiptStatus.notReported,
            ),
          ],
          currentPage: 1,
          lastPage: 1,
          total: 1,
        ),
      );

  Either<Failure, BansosProgramEntity> detailResult = const Right(
    BansosProgramEntity(
      id: 101,
      title: 'Paket Sembako Tahap 1',
      category: 'Sembako',
      description: 'Desc',
      organizer: 'Kel. Sukajadi',
      region: 'Kel. Sukajadi',
      status: BansosProgramStatus.active,
      myReceiptStatus: BansosReceiptStatus.notReported,
    ),
  );

  Either<Failure, BansosReceiptEntity> submitResult = Right(
    BansosReceiptEntity(
      id: 1,
      programId: 101,
      status: BansosReceiptStatus.pending,
      receivedDate: DateTime(2026, 12, 8),
      giverTier: BansosGiverTier.linmas,
      giverName: 'Agus Setiawan',
    ),
  );

  Either<Failure, BansosReceiptEntity> updateResult = Right(
    BansosReceiptEntity(
      id: 1,
      programId: 101,
      status: BansosReceiptStatus.pending,
      receivedDate: DateTime(2026, 12, 8),
      giverTier: BansosGiverTier.linmas,
      giverName: 'Agus Setiawan',
    ),
  );

  Either<Failure, void> deleteResult = const Right(null);

  int detailCalls = 0;

  @override
  void cancelPending() {}

  @override
  Future<Either<Failure, void>> deleteReceipt(int receiptId) async =>
      deleteResult;

  @override
  Future<Either<Failure, BansosProgramEntity>> getProgramDetail(
    int programId,
  ) async {
    detailCalls++;
    return detailResult;
  }

  @override
  Future<Either<Failure, BansosPaginatedProgramsEntity>> getPrograms({
    required String userId,
    int page = 1,
    int perPage = 15,
    String? search,
    BansosReceiptStatus? reportStatus,
    BansosProgramStatus? programStatus,
    String sortBy = 'latest',
  }) async => programsResult;

  @override
  Future<Either<Failure, List<BansosGiverOptionEntity>>> searchGivers({
    required bool isOfficer,
    int? programId,
    BansosGiverTier? tier,
    String query = '',
  }) async => const Right([]);

  @override
  Future<Either<Failure, BansosReceiptEntity>> submitReceipt({
    required int programId,
    required List<String> attachmentPaths,
    required String receivedDate,
    required String capturedAt,
    required BansosGiverTier giverTier,
    int? giverId,
    String? giverCode,
    required String giverName,
    String? notes,
    double? latitude,
    double? longitude,
    String? idempotencyKey,
  }) async => submitResult;

  @override
  Future<Either<Failure, BansosReceiptEntity>> updateReceipt({
    required int receiptId,
    List<String> newAttachmentPaths = const [],
    List<int> removedAttachmentIds = const [],
    required String receivedDate,
    required BansosGiverTier giverTier,
    int? giverId,
    String? giverCode,
    required String giverName,
    String? notes,
    double? latitude,
    double? longitude,
  }) async => updateResult;
}

class _FakeQueueDatasource extends OfflineQueueLocalDatasource {
  final List<OfflineQueueItem> items = [];
  int removeCalls = 0;

  @override
  Future<List<OfflineQueueItem>> getPending(String userId) async {
    return items.where((e) => e.userId == userId).toList();
  }

  @override
  Future<OfflineQueueItem> enqueue({
    required String userId,
    required OfflineFeatureType featureType,
    required Map<String, dynamic> payload,
    List<File> attachments = const [],
    String? clientRequestId,
    String attachmentFieldKey = 'attachments[]',
  }) async {
    final item = OfflineQueueItem(
      id: 'q_${items.length + 1}',
      clientRequestId: clientRequestId ?? 'uuid-1',
      featureType: featureType,
      userId: userId,
      status: OfflineItemStatus.pending,
      payload: payload,
      attachments: const [],
      createdAt: DateTime(2026, 12, 8),
      updatedAt: DateTime(2026, 12, 8),
    );
    items.add(item);
    return item;
  }

  @override
  Future<void> remove(String id) async {
    removeCalls++;
    items.removeWhere((e) => e.id == id);
  }
}

class _FakeSyncCoordinator extends OfflineSyncCoordinator {
  _FakeSyncCoordinator(OfflineQueueLocalDatasource ds)
      : super(queueDatasource: ds, currentUserIdResolver: () => '7');

  @override
  Future<void> syncNow({bool includeCellularLargeVideos = false}) async {}
}

void main() {
  late _FakeBansosRepository repo;
  late _FakeQueueDatasource queue;
  late _FakeSyncCoordinator sync;
  late BansosBloc bloc;

  setUp(() {
    repo = _FakeBansosRepository();
    queue = _FakeQueueDatasource();
    sync = _FakeSyncCoordinator(queue);
    bloc = BansosBloc(
      getProgramsUsecase: GetBansosProgramsUsecase(repo),
      getProgramDetailUsecase: GetBansosProgramDetailUsecase(repo),
      searchGiversUsecase: SearchBansosGiversUsecase(repo),
      submitReceiptUsecase: SubmitBansosReceiptUsecase(repo),
      updateReceiptUsecase: UpdateBansosReceiptUsecase(repo),
      deleteReceiptUsecase: DeleteBansosReceiptUsecase(repo),
      queueDatasource: queue,
      syncCoordinator: sync,
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test('FetchBansosPrograms merges localQueued items into programs', () async {
    queue.items.add(
      OfflineQueueItem(
        id: 'q1',
        clientRequestId: 'uuid-1',
        featureType: OfflineFeatureType.bansos,
        userId: '7',
        status: OfflineItemStatus.pending,
        payload: const {'program_id': 101, 'program_title': 'Paket Sembako Tahap 1'},
        attachments: const [],
        createdAt: DateTime(2026, 12, 8),
        updatedAt: DateTime(2026, 12, 8),
      ),
    );

    bloc.add(const FetchBansosProgramsEvent(userId: '7'));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.listStatus, BansosLoadStatus.loaded);
    expect(bloc.state.pendingQueueItems.length, 1);
    expect(
      bloc.state.programs.first.effectiveStatus,
      BansosReceiptStatus.localQueued,
    );
  });

  test('SubmitBansosReceipt enqueues locally on NetworkFailure', () async {
    repo.submitResult = const Left(NetworkFailure('Offline'));

    bloc.add(
      const SubmitBansosReceiptEvent(
        userId: '7',
        programId: 101,
        programTitle: 'Paket Sembako Tahap 1',
        attachmentPaths: [],
        receivedDate: '2026-12-08',
        giverTier: BansosGiverTier.linmas,
        giverName: 'Agus Setiawan',
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.submitStatus, BansosSubmitStatus.queuedOffline);
    expect(queue.items.length, 1);
    expect(queue.items.first.payload['captured_at'], isNotNull);
  });

  test('SubmitBansosReceipt exposes 422 fieldErrors on ValidationFailure', () async {
    repo.submitResult = const Left(
      ValidationFailure(
        'Validasi gagal',
        fieldErrors: {
          'giver_name': ['Wajib diisi'],
        },
      ),
    );

    bloc.add(
      const SubmitBansosReceiptEvent(
        userId: '7',
        programId: 101,
        programTitle: 'Paket Sembako',
        attachmentPaths: [],
        receivedDate: '2026-12-08',
        giverTier: BansosGiverTier.linmas,
        giverName: '',
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.submitStatus, BansosSubmitStatus.failure);
    expect(bloc.state.fieldErrors['giver_name'], isNotEmpty);
  });

  test('DeleteBansosReceipt on 409 conflict refreshes detail and list', () async {
    repo.deleteResult = const Left(
      ServerFailure('Program sudah ditutup', statusCode: 409),
    );

    bloc.add(
      const DeleteBansosReceiptEvent(
        userId: '7',
        programId: 101,
        receiptId: 501,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(bloc.state.submitStatus, BansosSubmitStatus.failure);
    expect(bloc.state.errorMessage, contains('Program sudah ditutup'));
    expect(repo.detailCalls, greaterThanOrEqualTo(1));
  });

  test('DeleteLocalQueuedBansos removes item from queue without API call', () async {
    queue.items.add(
      OfflineQueueItem(
        id: 'q1',
        clientRequestId: 'uuid-1',
        featureType: OfflineFeatureType.bansos,
        userId: '7',
        status: OfflineItemStatus.pending,
        payload: const {'program_id': 101},
        attachments: const [],
        createdAt: DateTime(2026, 12, 8),
        updatedAt: DateTime(2026, 12, 8),
      ),
    );

    bloc.add(const DeleteLocalQueuedBansosEvent(userId: '7', queueItemId: 'q1'));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(queue.removeCalls, 1);
    expect(queue.items, isEmpty);
  });
}
