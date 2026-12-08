part of 'jaga_budidaya_ikan_form_bloc.dart';

sealed class JagaBudidayaIkanFormEvent extends Equatable {
  const JagaBudidayaIkanFormEvent();

  @override
  List<Object?> get props => [];
}

class LoadBudidayaIkanSitesEvent extends JagaBudidayaIkanFormEvent {
  final bool fetchGps;

  const LoadBudidayaIkanSitesEvent({this.fetchGps = true});

  @override
  List<Object?> get props => [fetchGps];
}

class SubmitBudidayaIkanReportEvent extends JagaBudidayaIkanFormEvent {
  final int? editReportId;
  final BudidayaIkanReportSubmissionParams params;

  const SubmitBudidayaIkanReportEvent({
    this.editReportId,
    required this.params,
  });

  @override
  List<Object?> get props => [editReportId, params];
}

class ClearBudidayaIkanFormFeedbackEvent extends JagaBudidayaIkanFormEvent {
  const ClearBudidayaIkanFormFeedbackEvent();
}
