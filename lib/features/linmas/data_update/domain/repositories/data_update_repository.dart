import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/linmas/data_update/domain/entities/data_update_profile_entity.dart';
import 'package:akar/features/linmas/data_update/domain/entities/submit_data_update_params.dart';

abstract class DataUpdateRepository {
  Future<Either<Failure, DataUpdateProfileEntity>> getDataUpdateProfile();

  Future<Either<Failure, UserEntity>> submitDataUpdate(
    SubmitDataUpdateParams params,
  );

  void cancelPending();
}
