import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_site_entity.dart';

abstract class JagaBudidayaIkanRepository {
  Future<Either<Failure, List<BudidayaIkanSiteEntity>>> getSites({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  });

  Future<Either<Failure, BudidayaIkanReportPageEntity>> getMyReports({
    int page = 1,
    int perPage = 10,
    BudidayaIkanReportStatus? status,
    BudidayaIkanConditionStatus? condition,
    BudidayaIkanFishType? fishType,
    String? districtId,
    String? search,
  });

  Future<Either<Failure, BudidayaIkanReportEntity>> getReportDetail(int id);

  Future<Either<Failure, BudidayaIkanReportEntity>> createReport(
    BudidayaIkanReportSubmissionParams params,
  );

  Future<Either<Failure, BudidayaIkanReportEntity>> updateReport({
    required int id,
    required BudidayaIkanReportSubmissionParams params,
  });

  Future<Either<Failure, void>> deleteReport(int id);

  void cancelPending();
}
