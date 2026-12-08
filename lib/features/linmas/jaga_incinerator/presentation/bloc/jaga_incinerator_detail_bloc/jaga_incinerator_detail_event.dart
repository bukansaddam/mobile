part of 'jaga_incinerator_detail_bloc.dart';

sealed class JagaIncineratorDetailEvent extends Equatable {
  const JagaIncineratorDetailEvent();

  @override
  List<Object?> get props => [];
}

final class FetchIncineratorReportDetailEvent
    extends JagaIncineratorDetailEvent {
  final int reportId;

  const FetchIncineratorReportDetailEvent(this.reportId);

  @override
  List<Object?> get props => [reportId];
}

final class DeleteIncineratorReportEvent extends JagaIncineratorDetailEvent {
  final int reportId;

  const DeleteIncineratorReportEvent(this.reportId);

  @override
  List<Object?> get props => [reportId];
}

final class ClearIncineratorDetailFeedbackEvent
    extends JagaIncineratorDetailEvent {
  const ClearIncineratorDetailFeedbackEvent();
}
