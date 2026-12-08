import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/datasources/jaga_incinerator_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/models/incinerator_report_model.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/models/incinerator_unit_model.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_unit_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/repositories/jaga_incinerator_repository.dart';
import 'package:akar/utils/app_logger.dart';

class JagaIncineratorRepositoryImpl implements JagaIncineratorRepository {
  final JagaIncineratorRemoteDataSource _remoteDataSource;

  const JagaIncineratorRepositoryImpl({
    required this._remoteDataSource,
  });

  @override
  Future<Either<Failure, List<IncineratorUnitEntity>>> getUnits({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  }) {
    return _guard(() async {
      final units = await _remoteDataSource.getUnits(
        search: search,
        provinceId: provinceId,
        regencyId: regencyId,
        districtId: districtId,
        lat: lat,
        lng: lng,
      );
      return units.map((e) => e.toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, IncineratorReportPageEntity>> getMyReports({
    int page = 1,
    int perPage = 10,
    IncineratorReportStatus? status,
    IncineratorConditionStatus? condition,
    String? districtId,
    String? search,
  }) {
    return _guard(() async {
      final response = await _remoteDataSource.getMyReports(
        page: page,
        perPage: perPage,
        status: status?.apiValue,
        condition: condition?.apiValue,
        districtId: districtId,
        search: search,
      );
      return response.toEntity();
    });
  }

  @override
  Future<Either<Failure, IncineratorReportEntity>> getReportDetail(int id) {
    return _guard(() async {
      final model = await _remoteDataSource.getReportDetail(id);
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, IncineratorReportEntity>> createReport(
    IncineratorReportSubmissionParams params,
  ) {
    return _guard(() async {
      final model = await _remoteDataSource.createReport(params);
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, IncineratorReportEntity>> updateReport({
    required int id,
    required IncineratorReportSubmissionParams params,
  }) {
    return _guard(() async {
      final model = await _remoteDataSource.updateReport(id: id, params: params);
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, void>> deleteReport(int id) {
    return _guard(() => _remoteDataSource.deleteReport(id));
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
      AppLogger.e('[JAGA_INCINERATOR_REPO] ServerException', e, stackTrace);
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e, stackTrace) {
      AppLogger.e('[JAGA_INCINERATOR_REPO] Unexpected error', e, stackTrace);
      return const Left(
        ServerFailure('Terjadi kesalahan saat memproses laporan incinerator.'),
      );
    }
  }
}
