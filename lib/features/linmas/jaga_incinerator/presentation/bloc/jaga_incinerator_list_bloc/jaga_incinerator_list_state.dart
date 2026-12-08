part of 'jaga_incinerator_list_bloc.dart';

enum JagaIncineratorListStatus { initial, loading, loaded, failure }

class JagaIncineratorListState extends Equatable {
  final JagaIncineratorListStatus status;
  final List<IncineratorReportEntity> reports;
  final IncineratorSummaryEntity summary;
  final int currentPage;
  final int lastPage;
  final int totalCount;
  final bool isRefreshing;
  final bool isLoadingMore;
  final String searchQuery;
  final IncineratorReportStatus? selectedStatus;
  final IncineratorConditionStatus? selectedCondition;
  final String? selectedDistrictId;
  final String? selectedDistrictName;
  final String? errorMessage;
  final String? loadMoreErrorMessage;

  const JagaIncineratorListState({
    this.status = JagaIncineratorListStatus.initial,
    this.reports = const [],
    this.summary = const IncineratorSummaryEntity(),
    this.currentPage = 1,
    this.lastPage = 1,
    this.totalCount = 0,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.selectedStatus,
    this.selectedCondition,
    this.selectedDistrictId,
    this.selectedDistrictName,
    this.errorMessage,
    this.loadMoreErrorMessage,
  });

  bool get hasNextPage => currentPage < lastPage;

  int get activeFilterCount {
    var count = 0;
    if (selectedStatus != null) count++;
    if (selectedCondition != null) count++;
    if (selectedDistrictId != null && selectedDistrictId!.isNotEmpty) count++;
    return count;
  }

  bool get hasActiveFilter =>
      activeFilterCount > 0 || searchQuery.trim().isNotEmpty;

  Map<String, String> get availableDistricts {
    final map = <String, String>{};
    for (final report in reports) {
      final id = report.districtId?.trim() ?? '';
      final name = report.districtName.trim();
      if (id.isNotEmpty && name.isNotEmpty) {
        map[id] = name;
      } else if (name.isNotEmpty) {
        map[name] = name;
      }
    }
    return map;
  }

  JagaIncineratorListState copyWith({
    JagaIncineratorListStatus? status,
    List<IncineratorReportEntity>? reports,
    IncineratorSummaryEntity? summary,
    int? currentPage,
    int? lastPage,
    int? totalCount,
    bool? isRefreshing,
    bool? isLoadingMore,
    String? searchQuery,
    IncineratorReportStatus? selectedStatus,
    bool clearStatus = false,
    IncineratorConditionStatus? selectedCondition,
    bool clearCondition = false,
    String? selectedDistrictId,
    String? selectedDistrictName,
    bool clearDistrict = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? loadMoreErrorMessage,
    bool clearLoadMoreError = false,
  }) {
    return JagaIncineratorListState(
      status: status ?? this.status,
      reports: reports ?? this.reports,
      summary: summary ?? this.summary,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      totalCount: totalCount ?? this.totalCount,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedStatus: clearStatus
          ? null
          : (selectedStatus ?? this.selectedStatus),
      selectedCondition: clearCondition
          ? null
          : (selectedCondition ?? this.selectedCondition),
      selectedDistrictId: clearDistrict
          ? null
          : (selectedDistrictId ?? this.selectedDistrictId),
      selectedDistrictName: clearDistrict
          ? null
          : (selectedDistrictName ?? this.selectedDistrictName),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      loadMoreErrorMessage: clearLoadMoreError
          ? null
          : (loadMoreErrorMessage ?? this.loadMoreErrorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    reports,
    summary,
    currentPage,
    lastPage,
    totalCount,
    isRefreshing,
    isLoadingMore,
    searchQuery,
    selectedStatus,
    selectedCondition,
    selectedDistrictId,
    selectedDistrictName,
    errorMessage,
    loadMoreErrorMessage,
  ];
}
