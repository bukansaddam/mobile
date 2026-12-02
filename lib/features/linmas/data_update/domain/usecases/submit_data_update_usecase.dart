import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/linmas/data_update/domain/entities/submit_data_update_params.dart';
import 'package:akar/features/linmas/data_update/domain/repositories/data_update_repository.dart';

class SubmitDataUpdateUsecase {
  final DataUpdateRepository _repository;

  const SubmitDataUpdateUsecase(this._repository);

  Future<Either<Failure, UserEntity>> call(SubmitDataUpdateParams params) {
    return _repository.submitDataUpdate(params);
  }

  void cancel() {
    _repository.cancelPending();
  }
}
