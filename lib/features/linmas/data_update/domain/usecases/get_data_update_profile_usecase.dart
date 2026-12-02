import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/data_update/domain/entities/data_update_profile_entity.dart';
import 'package:akar/features/linmas/data_update/domain/repositories/data_update_repository.dart';

class GetDataUpdateProfileUsecase {
  final DataUpdateRepository _repository;

  const GetDataUpdateProfileUsecase(this._repository);

  Future<Either<Failure, DataUpdateProfileEntity>> call() {
    return _repository.getDataUpdateProfile();
  }

  void cancel() {
    _repository.cancelPending();
  }
}
