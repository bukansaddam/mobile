import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/auth/data/mappers/auth_mapper.dart';
import 'package:akar/features/masyarakat/linmas_application/data/datasources/linmas_application_remote_datasource.dart';
import 'package:akar/features/masyarakat/linmas_application/data/models/linmas_application_model.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/entities/linmas_application_entity.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/repositories/linmas_application_repository.dart';
import 'package:akar/features/survey/data/datasources/survey_local_datasource.dart';

class LinmasApplicationRepositoryImpl implements LinmasApplicationRepository {
  final LinmasApplicationRemoteDatasource remoteDatasource;
  final AuthLocalDatasource authLocalDatasource;
  final SurveyLocalDatasource? surveyLocalDatasource;

  LinmasApplicationRepositoryImpl({
    required this.remoteDatasource,
    required this.authLocalDatasource,
    this.surveyLocalDatasource,
  });

  @override
  Future<Either<Failure, LinmasApplicationEntity>> getMyApplication() async {
    try {
      final model = await remoteDatasource.getMyApplication();
      return Right(model.toDomain());
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, LinmasApplicationEntity>> submitApplication(
    SubmitLinmasApplicationParams params,
  ) async {
    try {
      final model = await remoteDatasource.submitApplication(params);
      return Right(model.toDomain());
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, AuthEntity>> activateLinmasRole({
    String? deviceId,
  }) async {
    try {
      final authModel = await remoteDatasource.activateLinmasRole(
        deviceId: deviceId,
      );
      if (authModel.accessToken.isNotEmpty) {
        await authLocalDatasource.saveToken(authModel.accessToken);
      }
      final refreshToken = authModel.refreshToken;
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await authLocalDatasource.saveRefreshToken(refreshToken);
      }
      await authLocalDatasource.saveUser(authModel.user);

      final isQuizCompleted =
          (authModel.isInitialQuizCompleted == true) ||
          (authModel.isInitialQuizFilled == true) ||
          (authModel.user.isInitialQuizCompleted == true) ||
          (authModel.user.isInitialQuizFilled == true);
      if (surveyLocalDatasource != null) {
        await surveyLocalDatasource!.setInitialSurveyCompleted(
          authModel.user.id,
          isQuizCompleted,
        );
      }

      return Right(authModel.toDomain());
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }
}
