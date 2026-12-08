import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_site_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/repositories/jaga_budidaya_ikan_repository.dart';

class GetBudidayaIkanSitesUseCase {
  final JagaBudidayaIkanRepository _repository;

  GetBudidayaIkanSitesUseCase(this._repository);

  Future<Either<Failure, List<BudidayaIkanSiteEntity>>> call({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  }) {
    return _repository.getSites(
      search: search,
      provinceId: provinceId,
      regencyId: regencyId,
      districtId: districtId,
      lat: lat,
      lng: lng,
    );
  }
}
