import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_location_entity.dart';
import 'package:akar/features/linmas/mijel/domain/repositories/mijel_repository.dart';

class GetMijelLocationsUseCase {
  final MijelRepository _repository;

  const GetMijelLocationsUseCase(this._repository);

  Future<Either<Failure, MijelLocationsResultEntity>> call({
    String? search,
    double? lat,
    double? lng,
  }) {
    return _repository.getLocations(search: search, lat: lat, lng: lng);
  }
}
