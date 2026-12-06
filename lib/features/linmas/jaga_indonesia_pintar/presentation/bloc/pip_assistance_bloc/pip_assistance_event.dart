part of 'pip_assistance_bloc.dart';

abstract class PipAssistanceEvent extends Equatable {
  const PipAssistanceEvent();

  @override
  List<Object?> get props => [];
}

class LoadPipAssistanceEvent extends PipAssistanceEvent {
  const LoadPipAssistanceEvent();
}

class RefreshPipAssistanceEvent extends PipAssistanceEvent {
  const RefreshPipAssistanceEvent();
}

class SubmitPipStudentProfileEvent extends PipAssistanceEvent {
  final PipStudentProfile profile;
  final bool isEdit;

  const SubmitPipStudentProfileEvent({
    required this.profile,
    required this.isEdit,
  });

  @override
  List<Object?> get props => [profile, isEdit];
}
