import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/mijel/data/datasources/mijel_remote_datasource.dart';
import 'package:akar/features/linmas/mijel/data/models/mijel_deposit_model.dart';
import 'package:akar/features/linmas/mijel/data/models/mijel_location_model.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_location_entity.dart';
import 'package:akar/features/linmas/mijel/domain/repositories/mijel_repository.dart';
import 'package:akar/utils/app_logger.dart';

class MijelRepositoryImpl implements MijelRepository {
  final MijelRemoteDataSource _remoteDataSource;

  const MijelRepositoryImpl({required MijelRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, MijelPaginatedDepositsEntity>> getMyDeposits({
    int page = 1,
    int perPage = 10,
    MijelSortBy sortBy = MijelSortBy.date,
    MijelSortDirection sortDirection = MijelSortDirection.desc,
    int? locationId,
    String? dateFrom,
    String? dateTo,
  }) {
    return _guard(() async {
      final response = await _remoteDataSource.getMyDeposits(
        page: page,
        perPage: perPage,
        sortBy: sortBy.apiValue,
        sortDirection: sortDirection.apiValue,
        locationId: locationId,
        dateFrom: dateFrom,
        dateTo: dateTo,
      );
      return response.toEntity();
    });
  }

  @override
  Future<Either<Failure, MijelLocationsResultEntity>> getLocations({
    String? search,
    double? lat,
    double? lng,
  }) {
    return _guard(() async {
      final response = await _remoteDataSource.getLocations(
        search: search,
        lat: lat,
        lng: lng,
      );
      return response.toEntity();
    });
  }

  @override
  Future<Either<Failure, MijelDepositEntity>> createDeposit({
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    String? idempotencyKey,
  }) {
    return _guard(() async {
      final model = await _remoteDataSource.createDeposit(
        locationId: locationId,
        volumeLiter: volumeLiter,
        reportDate: reportDate,
        notes: notes,
        photoPath: photoPath,
        idempotencyKey: idempotencyKey,
      );
      return model.toEntity();
    });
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
  }) {
    return _guard(() async {
      final model = await _remoteDataSource.updateDeposit(
        id: id,
        locationId: locationId,
        volumeLiter: volumeLiter,
        reportDate: reportDate,
        notes: notes,
        photoPath: photoPath,
        removePhoto: removePhoto,
      );
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, void>> deleteDeposit(int id) {
    return _guard(() => _remoteDataSource.deleteDeposit(id));
  }

  @override
  void cancelPending() => _remoteDataSource.cancelPending();

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on ValidationException catch (e) {
      return Left(
        ValidationFailure(
          e.message,
          statusCode: e.statusCode,
          fieldErrors: e.errors ?? const {},
        ),
      );
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message, statusCode: e.statusCode));
    } on UnauthorizedException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on NotFoundException catch (e) {
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } on ServerException catch (e, stackTrace) {
      AppLogger.e('[MIJEL_REPO] ServerException', e, stackTrace);
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e, stackTrace) {
      AppLogger.e('[MIJEL_REPO] Unexpected error', e, stackTrace);
      return const Left(
        ServerFailure('Terjadi kesalahan saat memproses data mijel.'),
      );
    }
  }
}
