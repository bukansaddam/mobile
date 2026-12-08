part of 'jaga_budidaya_ikan_list_bloc.dart';

sealed class JagaBudidayaIkanListEvent extends Equatable {
  const JagaBudidayaIkanListEvent();

  @override
  List<Object?> get props => [];
}

class FetchBudidayaIkanReportsEvent extends JagaBudidayaIkanListEvent {
  final bool isRefresh;

  const FetchBudidayaIkanReportsEvent({this.isRefresh = false});

  @override
  List<Object?> get props => [isRefresh];
}

class LoadMoreBudidayaIkanReportsEvent extends JagaBudidayaIkanListEvent {
  const LoadMoreBudidayaIkanReportsEvent();
}

class SearchBudidayaIkanReportsEvent extends JagaBudidayaIkanListEvent {
  final String query;

  const SearchBudidayaIkanReportsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class ApplyBudidayaIkanFilterEvent extends JagaBudidayaIkanListEvent {
  final BudidayaIkanReportStatus? status;
  final BudidayaIkanConditionStatus? condition;
  final BudidayaIkanFishType? fishType;
  final String? districtId;
  final String? districtName;

  const ApplyBudidayaIkanFilterEvent({
    this.status,
    this.condition,
    this.fishType,
    this.districtId,
    this.districtName,
  });

  @override
  List<Object?> get props => [
    status,
    condition,
    fishType,
    districtId,
    districtName,
  ];
}

class ResetBudidayaIkanFilterEvent extends JagaBudidayaIkanListEvent {
  const ResetBudidayaIkanFilterEvent();
}
