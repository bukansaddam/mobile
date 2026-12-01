import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/entities/linmas_application_entity.dart';

abstract class LinmasApplicationRepository {
  Future<Either<Failure, LinmasApplicationEntity>> getMyApplication();

  Future<Either<Failure, LinmasApplicationEntity>> submitApplication(
    SubmitLinmasApplicationParams params,
  );

  Future<Either<Failure, AuthEntity>> activateLinmasRole({String? deviceId});
}
