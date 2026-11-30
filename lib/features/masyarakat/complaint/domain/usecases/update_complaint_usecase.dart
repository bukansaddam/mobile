import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/masyarakat/complaint/domain/entities/complaint_report_entity.dart';
import 'package:akar/features/masyarakat/complaint/domain/repositories/complaint_repository.dart';

class UpdateComplaintUsecase {
  final ComplaintRepository repository;

  const UpdateComplaintUsecase(this.repository);

  Future<Either<Failure, ComplaintReportEntity>> call({
    required String id,
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    List<File> attachments = const [],
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    bool skipMediaPreparation = false,
  }) {
    return repository.updateComplaint(
      id: id,
      title: title,
      description: description,
      address: address,
      latitude: latitude,
      longitude: longitude,
      attachments: attachments,
      category: category,
      categoryId: categoryId,
      isInsidentil: isInsidentil,
      skipMediaPreparation: skipMediaPreparation,
    );
  }
}
