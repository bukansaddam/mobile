import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/activation/domain/entities/activation_submission_entity.dart';
import 'package:akar/features/linmas/activation/domain/repositories/activation_repository.dart';

class UpdateActivationReportUsecase {
  final ActivationRepository repository;

  UpdateActivationReportUsecase(this.repository);

  Future<Either<Failure, ActivationSubmissionEntity>> call({
    required int participantId,
    required int submissionId,
    List<File> attachments = const [],
    String? notes,
    String? receiverNik,
    String? receiverName,
    bool skipMediaPreparation = false,
  }) => repository.updateActivationReport(
    participantId: participantId,
    submissionId: submissionId,
    attachments: attachments,
    notes: notes,
    receiverNik: receiverNik,
    receiverName: receiverName,
    skipMediaPreparation: skipMediaPreparation,
  );
}
