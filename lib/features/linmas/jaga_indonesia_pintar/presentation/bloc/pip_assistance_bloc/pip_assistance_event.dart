part of 'pip_assistance_bloc.dart';

sealed class PipAssistanceEvent extends Equatable {
  const PipAssistanceEvent();

  @override
  List<Object?> get props => const [];
}

class LoadPipAssistanceEvent extends PipAssistanceEvent {
  const LoadPipAssistanceEvent();
}

class RefreshPipAssistanceEvent extends PipAssistanceEvent {
  final Completer<void>? completer;

  const RefreshPipAssistanceEvent({this.completer});

  @override
  List<Object?> get props => [completer];
}

class SubmitPipStudentProfileEvent extends PipAssistanceEvent {
  final PipStudentProfile profile;
  final bool isEdit;
  final bool declarationAccepted;

  const SubmitPipStudentProfileEvent({
    required this.profile,
    required this.isEdit,
    this.declarationAccepted = true,
  });

  @override
  List<Object?> get props => [profile, isEdit, declarationAccepted];
}
