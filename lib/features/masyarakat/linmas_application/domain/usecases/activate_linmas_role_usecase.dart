import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/repositories/linmas_application_repository.dart';

class ActivateLinmasRoleUsecase {
  final LinmasApplicationRepository _repository;

  const ActivateLinmasRoleUsecase(this._repository);

  Future<Either<Failure, AuthEntity>> call({String? deviceId}) {
    return _repository.activateLinmasRole(deviceId: deviceId);
  }
}
