import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_unit_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/repositories/jaga_incinerator_repository.dart';

class GetIncineratorUnitsUseCase {
  final JagaIncineratorRepository _repository;

  const GetIncineratorUnitsUseCase(this._repository);

  Future<Either<Failure, List<IncineratorUnitEntity>>> call({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  }) {
    return _repository.getUnits(
      search: search,
      provinceId: provinceId,
      regencyId: regencyId,
      districtId: districtId,
      lat: lat,
      lng: lng,
    );
  }
}
