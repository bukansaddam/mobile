import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/activation/domain/entities/activation_run_entity.dart';
import 'package:akar/features/linmas/activation/domain/entities/activation_submission_entity.dart';

abstract class ActivationRepository {
  Future<Either<Failure, List<ActivationRunEntity>>> getActivationRuns({
    int? page,
    int? perPage,
    String? status,
  });

  Future<Either<Failure, List<ActivationSubmissionEntity>>>
  getActivationSubmissions({required String participantId});

  Future<Either<Failure, ActivationSubmissionEntity>> submitActivationReport({
    required String participantId,
    required List<File> attachments,
    String? notes,
    String? receiverNik,
    String? receiverName,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  });

  Future<Either<Failure, ActivationSubmissionEntity>> updateActivationReport({
    required int participantId,
    required int submissionId,
    List<File> attachments = const [],
    String? notes,
    String? receiverNik,
    String? receiverName,
    bool skipMediaPreparation = false,
  });

  Future<Either<Failure, void>> deleteActivationReport({
    required int participantId,
    required int submissionId,
  });
}
