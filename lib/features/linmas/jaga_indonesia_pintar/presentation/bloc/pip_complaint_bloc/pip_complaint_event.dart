part of 'pip_complaint_bloc.dart';

abstract class PipComplaintEvent extends Equatable {
  const PipComplaintEvent();

  @override
  List<Object?> get props => [];
}

class LoadPipComplaintsEvent extends PipComplaintEvent {
  const LoadPipComplaintsEvent();
}

class FilterPipComplaintsEvent extends PipComplaintEvent {
  final PipComplaintStatus? filter;

  const FilterPipComplaintsEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}

class CreatePipComplaintEvent extends PipComplaintEvent {
  final PipComplaintCategory category;
  final String title;
  final String description;
  final String phoneNumber;
  final String? attachmentPath;
  final String? studentSummary;

  const CreatePipComplaintEvent({
    required this.category,
    required this.title,
    required this.description,
    required this.phoneNumber,
    this.attachmentPath,
    this.studentSummary,
  });

  @override
  List<Object?> get props => [
    category,
    title,
    description,
    phoneNumber,
    attachmentPath,
    studentSummary,
  ];
}
