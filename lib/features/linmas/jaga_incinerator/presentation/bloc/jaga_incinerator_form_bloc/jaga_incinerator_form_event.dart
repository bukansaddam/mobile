part of 'jaga_incinerator_form_bloc.dart';

sealed class JagaIncineratorFormEvent extends Equatable {
  const JagaIncineratorFormEvent();

  @override
  List<Object?> get props => [];
}

final class LoadIncineratorUnitsEvent extends JagaIncineratorFormEvent {
  final bool fetchGps;

  const LoadIncineratorUnitsEvent({this.fetchGps = true});

  @override
  List<Object?> get props => [fetchGps];
}

final class SubmitIncineratorReportEvent extends JagaIncineratorFormEvent {
  final int? editReportId;
  final IncineratorReportSubmissionParams params;

  const SubmitIncineratorReportEvent({
    this.editReportId,
    required this.params,
  });

  @override
  List<Object?> get props => [editReportId, params];
}

final class ClearIncineratorFormFeedbackEvent extends JagaIncineratorFormEvent {
  const ClearIncineratorFormFeedbackEvent();
}
