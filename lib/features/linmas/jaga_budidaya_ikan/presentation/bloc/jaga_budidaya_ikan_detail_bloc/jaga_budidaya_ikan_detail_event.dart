part of 'jaga_budidaya_ikan_detail_bloc.dart';

sealed class JagaBudidayaIkanDetailEvent extends Equatable {
  const JagaBudidayaIkanDetailEvent();

  @override
  List<Object?> get props => [];
}

class FetchBudidayaIkanReportDetailEvent extends JagaBudidayaIkanDetailEvent {
  final int reportId;

  const FetchBudidayaIkanReportDetailEvent(this.reportId);

  @override
  List<Object?> get props => [reportId];
}

class DeleteBudidayaIkanReportEvent extends JagaBudidayaIkanDetailEvent {
  final int reportId;

  const DeleteBudidayaIkanReportEvent(this.reportId);

  @override
  List<Object?> get props => [reportId];
}

class ClearBudidayaIkanDetailFeedbackEvent extends JagaBudidayaIkanDetailEvent {
  const ClearBudidayaIkanDetailFeedbackEvent();
}
