part of 'complaint_detail_bloc.dart';

abstract class ComplaintDetailEvent extends Equatable {
  const ComplaintDetailEvent();

  @override
  List<Object?> get props => [];
}

class FetchComplaintDetailEvent extends ComplaintDetailEvent {
  final String id;

  const FetchComplaintDetailEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class DeleteComplaintEvent extends ComplaintDetailEvent {
  final String id;
  final bool isInsidentil;

  const DeleteComplaintEvent({required this.id, this.isInsidentil = false});

  @override
  List<Object?> get props => [id, isInsidentil];
}
