import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_location_entity.dart';

/// Kontrak repository domain untuk modul Mijel (Minyak Jelantah).
abstract class MijelRepository {
  Future<Either<Failure, MijelPaginatedDepositsEntity>> getMyDeposits({
    int page = 1,
    int perPage = 10,
    MijelSortBy sortBy = MijelSortBy.date,
    MijelSortDirection sortDirection = MijelSortDirection.desc,
    int? locationId,
    String? dateFrom,
    String? dateTo,
  });

  Future<Either<Failure, MijelLocationsResultEntity>> getLocations({
    String? search,
    double? lat,
    double? lng,
  });

  Future<Either<Failure, MijelDepositEntity>> createDeposit({
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    String? idempotencyKey,
  });

  Future<Either<Failure, MijelDepositEntity>> updateDeposit({
    required int id,
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    bool removePhoto = false,
  });

  Future<Either<Failure, void>> deleteDeposit(int id);

  void cancelPending();
}
