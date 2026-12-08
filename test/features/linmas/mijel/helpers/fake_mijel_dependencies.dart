import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/auth/data/models/auth_model.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_location_entity.dart';
import 'package:akar/features/linmas/mijel/domain/repositories/mijel_repository.dart';

class FakeMijelRepository implements MijelRepository {
  Either<Failure, MijelPaginatedDepositsEntity>? nextDepositsResult;
  Future<Either<Failure, MijelPaginatedDepositsEntity>> Function({
    required int page,
    required int perPage,
    required MijelSortBy sortBy,
    required MijelSortDirection sortDirection,
    int? locationId,
    String? dateFrom,
    String? dateTo,
  })? onGetMyDeposits;

  Either<Failure, MijelLocationsResultEntity> nextLocationsResult =
      const Right(MijelLocationsResultEntity());
  Either<Failure, MijelDepositEntity>? nextCreateResult;
  Either<Failure, MijelDepositEntity>? nextUpdateResult;
  Either<Failure, void> nextDeleteResult = const Right(null);

  int getDepositsCalls = 0;
  int? lastUpdateId;
  bool? lastUpdateRemovePhoto;
  String? lastUpdatePhotoPath;
  String? lastDateFrom;
  String? lastDateTo;

  @override
  Future<Either<Failure, MijelPaginatedDepositsEntity>> getMyDeposits({
    int page = 1,
    int perPage = 10,
    MijelSortBy sortBy = MijelSortBy.date,
    MijelSortDirection sortDirection = MijelSortDirection.desc,
    int? locationId,
    String? dateFrom,
    String? dateTo,
  }) async {
    getDepositsCalls++;
    lastDateFrom = dateFrom;
    lastDateTo = dateTo;
    if (onGetMyDeposits != null) {
      return onGetMyDeposits!(
        page: page,
        perPage: perPage,
        sortBy: sortBy,
        sortDirection: sortDirection,
        locationId: locationId,
        dateFrom: dateFrom,
        dateTo: dateTo,
      );
    }
    return nextDepositsResult ??
        const Right(MijelPaginatedDepositsEntity());
  }

  @override
  Future<Either<Failure, MijelLocationsResultEntity>> getLocations({
    String? search,
    double? lat,
    double? lng,
  }) async {
    return nextLocationsResult;
  }

  @override
  Future<Either<Failure, MijelDepositEntity>> createDeposit({
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    String? idempotencyKey,
  }) async {
    return nextCreateResult ??
        Right(
          sampleDeposit(
            id: 100,
            locationId: locationId,
            volumeLiter: volumeLiter,
            reportDate: reportDate,
          ),
        );
  }

  @override
  Future<Either<Failure, MijelDepositEntity>> updateDeposit({
    required int id,
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    bool removePhoto = false,
  }) async {
    lastUpdateId = id;
    lastUpdateRemovePhoto = removePhoto;
    lastUpdatePhotoPath = photoPath;
    return nextUpdateResult ??
        Right(
          sampleDeposit(
            id: id,
            locationId: locationId,
            volumeLiter: volumeLiter,
            reportDate: reportDate,
          ),
        );
  }

  @override
  Future<Either<Failure, void>> deleteDeposit(int id) async => nextDeleteResult;

  @override
  void cancelPending() {}
}

class FakeMijelOfflineQueue extends OfflineQueueLocalDatasource {
  final List<OfflineQueueItem> enqueued = [];

  FakeMijelOfflineQueue()
      : super(rootDirectory: () async => Directory.systemTemp);

  @override
  Future<OfflineQueueItem> enqueue({
    required OfflineFeatureType featureType,
    required String userId,
    required Map<String, dynamic> payload,
    List<File> attachments = const [],
    List<String> attachmentPaths = const [],
    String attachmentFieldKey = 'attachments[]',
    bool requiresCellularConsent = false,
    String? clientRequestId,
  }) async {
    final now = DateTime.now();
    final item = OfflineQueueItem(
      id: 'fake-${enqueued.length + 1}',
      clientRequestId: clientRequestId ?? 'uuid-${enqueued.length + 1}',
      featureType: featureType,
      userId: userId,
      payload: payload,
      attachments: attachments
          .map(
            (f) => OfflineAttachment(
              fieldKey: attachmentFieldKey,
              localPath: f.path,
              originalName: f.path.split('/').last,
              mimeType: 'image/webp',
              sizeBytes: 0,
              isVideo: false,
            ),
          )
          .toList(),
      createdAt: now,
      updatedAt: now,
    );
    enqueued.add(item);
    return item;
  }
}

class FakeMijelAuthLocalDataSource implements AuthLocalDatasource {
  @override
  Future<UserModel?> getUser() async => const UserModel(
    id: 7,
    name: 'Petugas Uji',
    email: 'petugas@example.com',
    role: 'officer',
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

MijelDepositEntity sampleDeposit({
  int id = 1,
  String code = 'MJL-2026-001',
  int locationId = 1,
  String locationName = 'Titik Kumpul RW 04 Sukamaju',
  double volumeLiter = 12.5,
  double pricePerLiter = 6000.0,
  double? totalValue,
  String reportDate = '2026-12-08',
  MijelDepositStatus status = MijelDepositStatus.pending,
  String? rejectionReason,
  String? notes,
  String? photoUrl,
}) {
  return MijelDepositEntity(
    id: id,
    code: code,
    locationId: locationId,
    locationName: locationName,
    locationAddress: 'Jl. Melati Raya No. 14',
    locationVillage: 'Sukamaju',
    volumeLiter: volumeLiter,
    pricePerLiter: pricePerLiter,
    totalValue: totalValue ?? (volumeLiter * pricePerLiter),
    reportDate: reportDate,
    status: status,
    statusLabel: status.defaultLabel,
    rejectionReason: rejectionReason,
    notes: notes,
    photoUrl: photoUrl,
    createdAt: DateTime(2026, 12, 8, 9, 30),
    updatedAt: DateTime(2026, 12, 8, 9, 30),
  );
}
