import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_unit_entity.dart';

abstract class JagaIncineratorRepository {
  Future<Either<Failure, List<IncineratorUnitEntity>>> getUnits({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  });

  Future<Either<Failure, IncineratorReportPageEntity>> getMyReports({
    int page = 1,
    int perPage = 10,
    IncineratorReportStatus? status,
    IncineratorConditionStatus? condition,
    String? districtId,
    String? search,
  });

  Future<Either<Failure, IncineratorReportEntity>> getReportDetail(int id);

  Future<Either<Failure, IncineratorReportEntity>> createReport(
    IncineratorReportSubmissionParams params,
  );

  Future<Either<Failure, IncineratorReportEntity>> updateReport({
    required int id,
    required IncineratorReportSubmissionParams params,
  });

  Future<Either<Failure, void>> deleteReport(int id);

  void cancelPending();
}
