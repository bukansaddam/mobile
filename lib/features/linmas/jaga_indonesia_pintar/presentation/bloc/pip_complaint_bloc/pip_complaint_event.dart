part of 'pip_complaint_bloc.dart';

sealed class PipComplaintEvent extends Equatable {
  const PipComplaintEvent();

  @override
  List<Object?> get props => const [];
}

class LoadPipComplaintsEvent extends PipComplaintEvent {
  final Completer<void>? completer;

  const LoadPipComplaintsEvent({this.completer});

  @override
  List<Object?> get props => [completer];
}

class FilterPipComplaintsEvent extends PipComplaintEvent {
  final PipComplaintStatus? filter;

  const FilterPipComplaintsEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}

class SearchPipComplaintsEvent extends PipComplaintEvent {
  final String query;

  const SearchPipComplaintsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class ApplyPipComplaintFilterEvent extends PipComplaintEvent {
  final PipComplaintStatus? status;
  final PipComplaintCategory? category;

  const ApplyPipComplaintFilterEvent({this.status, this.category});

  @override
  List<Object?> get props => [status, category];
}

class LoadMorePipComplaintsEvent extends PipComplaintEvent {
  const LoadMorePipComplaintsEvent();
}

class LoadPipComplaintDetailEvent extends PipComplaintEvent {
  final String id;
  final Completer<void>? completer;

  const LoadPipComplaintDetailEvent(this.id, {this.completer});

  @override
  List<Object?> get props => [id, completer];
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
