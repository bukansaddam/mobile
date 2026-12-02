import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/auth/data/mappers/auth_mapper.dart';
import 'package:akar/features/linmas/data_update/data/datasources/data_update_remote_datasource.dart';
import 'package:akar/features/linmas/data_update/data/models/data_update_profile_model.dart';
import 'package:akar/features/linmas/data_update/domain/entities/data_update_profile_entity.dart';
import 'package:akar/features/linmas/data_update/domain/entities/submit_data_update_params.dart';
import 'package:akar/features/linmas/data_update/domain/repositories/data_update_repository.dart';
import 'package:akar/utils/app_logger.dart';

class DataUpdateRepositoryImpl implements DataUpdateRepository {
  final DataUpdateRemoteDatasource remoteDatasource;
  final AuthLocalDatasource authLocalDatasource;

  DataUpdateRepositoryImpl({
    required this.remoteDatasource,
    required this.authLocalDatasource,
  });

  @override
  Future<Either<Failure, DataUpdateProfileEntity>> getDataUpdateProfile() async {
    try {
      final model = await remoteDatasource.getDataUpdateProfile();
      final entity = model.toDomain();
      if (!entity.requiresDataUpdate) {
        final cachedUser = await authLocalDatasource.getUser();
        if (cachedUser != null) {
          await authLocalDatasource.saveUser(
            cachedUser.copyWith(
              needsDataUpdate: false,
              isDataUpdated: true,
              dataUpdatedAt: entity.dataUpdatedAt ?? cachedUser.dataUpdatedAt,
              completionPercentage:
                  entity.completionPercentage ?? cachedUser.completionPercentage,
            ),
          );
        }
      }
      return Right(entity);
    } catch (e, s) {
      AppLogger.e(
        '[DATA_UPDATE_REPO] getDataUpdateProfile failed (${e.runtimeType})',
        null,
        s,
      );
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> submitDataUpdate(
    SubmitDataUpdateParams params,
  ) async {
    try {
      final incomingModel = await remoteDatasource.submitDataUpdate(params);
      final cachedUser = await authLocalDatasource.getUser();
      final merged = cachedUser != null
          ? incomingModel.mergePreservedSessionFields(cachedUser)
          : incomingModel;
      final finalized = merged.copyWith(
        needsDataUpdate: false,
        isDataUpdated: true,
        completionPercentage: merged.completionPercentage ?? 100,
      );
      await authLocalDatasource.saveUser(finalized);
      return Right(finalized.toDomain());
    } on FileSecurityException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e, s) {
      AppLogger.e(
        '[DATA_UPDATE_REPO] submitDataUpdate failed (${e.runtimeType})',
        null,
        s,
      );
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  void cancelPending() {
    remoteDatasource.cancelPending();
  }
}
