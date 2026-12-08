import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/datasources/jaga_budidaya_ikan_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_site_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/repositories/jaga_budidaya_ikan_repository.dart';
import 'package:akar/utils/app_logger.dart';

class JagaBudidayaIkanRepositoryImpl implements JagaBudidayaIkanRepository {
  final JagaBudidayaIkanRemoteDataSource _remoteDataSource;

  const JagaBudidayaIkanRepositoryImpl({
    required JagaBudidayaIkanRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, List<BudidayaIkanSiteEntity>>> getSites({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  }) {
    return _guard(() async {
      final sites = await _remoteDataSource.getSites(
        search: search,
        provinceId: provinceId,
        regencyId: regencyId,
        districtId: districtId,
        lat: lat,
        lng: lng,
      );
      return sites.map((e) => e.toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, BudidayaIkanReportPageEntity>> getMyReports({
    int page = 1,
    int perPage = 10,
    BudidayaIkanReportStatus? status,
    BudidayaIkanConditionStatus? condition,
    BudidayaIkanFishType? fishType,
    String? districtId,
    String? search,
  }) {
    return _guard(() async {
      final response = await _remoteDataSource.getMyReports(
        page: page,
        perPage: perPage,
        status: status?.apiValue,
        condition: condition?.apiValue,
        fishType: fishType?.apiValue,
        districtId: districtId,
        search: search,
      );
      return response.toEntity();
    });
  }

  @override
  Future<Either<Failure, BudidayaIkanReportEntity>> getReportDetail(int id) {
    return _guard(() async {
      final model = await _remoteDataSource.getReportDetail(id);
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, BudidayaIkanReportEntity>> createReport(
    BudidayaIkanReportSubmissionParams params,
  ) {
    return _guard(() async {
      final model = await _remoteDataSource.createReport(params);
      return model.toEntity();
    });
  }

  @override
  Future<Either<Failure, BudidayaIkanReportEntity>> updateReport({
    required int id,
    required BudidayaIkanReportSubmissionParams params,
  }) {
    return _guard(() async {
      final model = await _remoteDataSource.updateReport(
        id: id,
        params: params,
      );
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
      AppLogger.e('[JAGA_BUDIDAYA_IKAN_REPO] ServerException', e, stackTrace);
      return Left(ServerFailure(e.message, statusCode: e.statusCode));
    } catch (e, stackTrace) {
      AppLogger.e(
        '[JAGA_BUDIDAYA_IKAN_REPO] Unexpected error',
        e,
        stackTrace,
      );
      return const Left(
        ServerFailure('Terjadi kesalahan saat memproses laporan budidaya ikan.'),
      );
    }
  }
}
