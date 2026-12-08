part of 'jaga_incinerator_list_bloc.dart';

sealed class JagaIncineratorListEvent extends Equatable {
  const JagaIncineratorListEvent();

  @override
  List<Object?> get props => [];
}

final class FetchIncineratorReportsEvent extends JagaIncineratorListEvent {
  final bool isRefresh;

  const FetchIncineratorReportsEvent({this.isRefresh = false});

  @override
  List<Object?> get props => [isRefresh];
}

final class LoadMoreIncineratorReportsEvent extends JagaIncineratorListEvent {
  const LoadMoreIncineratorReportsEvent();
}

final class SearchIncineratorReportsEvent extends JagaIncineratorListEvent {
  final String query;

  const SearchIncineratorReportsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

final class ApplyIncineratorFilterEvent extends JagaIncineratorListEvent {
  final IncineratorReportStatus? status;
  final IncineratorConditionStatus? condition;
  final String? districtId;
  final String? districtName;

  const ApplyIncineratorFilterEvent({
    this.status,
    this.condition,
    this.districtId,
    this.districtName,
  });

  @override
  List<Object?> get props => [status, condition, districtId, districtName];
}

final class ResetIncineratorFilterEvent extends JagaIncineratorListEvent {
  const ResetIncineratorFilterEvent();
}
