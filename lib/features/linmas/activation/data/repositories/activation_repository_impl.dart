import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/features/linmas/activation/data/datasources/activation_remote_datasource.dart';
import 'package:akar/features/linmas/activation/data/mappers/activation_run_mapper.dart';
import 'package:akar/features/linmas/activation/data/mappers/activation_submission_mapper.dart';
import 'package:akar/features/linmas/activation/domain/repositories/activation_repository.dart';

class ActivationRepositoryImpl implements ActivationRepository {
  final ActivationRemoteDatasource remoteDatasource;

  ActivationRepositoryImpl({required this.remoteDatasource});

  @override
  Future<Either<Failure, List<ActivationRunEntity>>> getActivationRuns({
    int? page,
    int? perPage,
    String? status,
  }) async {
    try {
      final responseModel = await remoteDatasource.getActivationRuns(
        page: page,
        perPage: perPage,
        status: status,
      );
      final entities = responseModel.data.map((m) => m.toDomain()).toList();
      return Right(entities);
    } catch (e) {
      return Left(ServerFailure(ErrorUtils.parseErrorMessage(e)));
    }
  }

  @override
  Future<Either<Failure, List<ActivationSubmissionEntity>>>
  getActivationSubmissions({required String participantId}) async {
    try {
      final models = await remoteDatasource.getActivationSubmissions(
        participantId: participantId,
      );
      return Right(models.map((model) => model.toDomain()).toList());
    } catch (e) {
      return Left(ServerFailure(ErrorUtils.parseErrorMessage(e)));
    }
  }

  @override
  Future<Either<Failure, ActivationSubmissionEntity>> submitActivationReport({
    required String participantId,
    required List<File> attachments,
    String? notes,
    String? receiverNik,
    String? receiverName,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    try {
      final responseModel = await remoteDatasource.submitActivationReport(
        participantId: participantId,
        attachments: attachments,
        notes: notes,
        receiverNik: receiverNik,
        receiverName: receiverName,
        idempotencyKey: idempotencyKey,
        skipMediaPreparation: skipMediaPreparation,
      );
      return Right(responseModel.toDomain());
    } on FileSecurityException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, ActivationSubmissionEntity>> updateActivationReport({
    required int participantId,
    required int submissionId,
    List<File> attachments = const [],
    String? notes,
    String? receiverNik,
    String? receiverName,
    bool skipMediaPreparation = false,
  }) async {
    try {
      final responseModel = await remoteDatasource.updateActivationReport(
        participantId: participantId,
        submissionId: submissionId,
        attachments: attachments,
        notes: notes,
        receiverNik: receiverNik,
        receiverName: receiverName,
        skipMediaPreparation: skipMediaPreparation,
      );
      return Right(responseModel.toDomain());
    } on FileSecurityException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, void>> deleteActivationReport({
    required int participantId,
    required int submissionId,
  }) async {
    try {
      await remoteDatasource.deleteActivationReport(
        participantId: participantId,
        submissionId: submissionId,
      );
      return const Right(null);
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }
}
