part of 'jaga_budidaya_ikan_list_bloc.dart';

enum JagaBudidayaIkanListStatus { initial, loading, loaded, failure }

class JagaBudidayaIkanListState extends Equatable {
  final JagaBudidayaIkanListStatus status;
  final List<BudidayaIkanReportEntity> reports;
  final BudidayaIkanSummaryEntity summary;
  final Map<String, String> availableDistricts;
  final int currentPage;
  final int lastPage;
  final int totalCount;
  final bool isRefreshing;
  final bool isLoadingMore;
  final String searchQuery;
  final BudidayaIkanReportStatus? selectedStatus;
  final BudidayaIkanConditionStatus? selectedCondition;
  final BudidayaIkanFishType? selectedFishType;
  final String? selectedDistrictId;
  final String? selectedDistrictName;
  final String? errorMessage;
  final String? loadMoreErrorMessage;

  const JagaBudidayaIkanListState({
    this.status = JagaBudidayaIkanListStatus.initial,
    this.reports = const [],
    this.summary = const BudidayaIkanSummaryEntity(),
    this.availableDistricts = const {},
    this.currentPage = 1,
    this.lastPage = 1,
    this.totalCount = 0,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.selectedStatus,
    this.selectedCondition,
    this.selectedFishType,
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
    if (selectedFishType != null) count++;
    if (selectedDistrictId != null && selectedDistrictId!.isNotEmpty) count++;
    return count;
  }

  bool get hasActiveQueryOrFilter =>
      searchQuery.trim().isNotEmpty || activeFilterCount > 0;

  JagaBudidayaIkanListState copyWith({
    JagaBudidayaIkanListStatus? status,
    List<BudidayaIkanReportEntity>? reports,
    BudidayaIkanSummaryEntity? summary,
    Map<String, String>? availableDistricts,
    int? currentPage,
    int? lastPage,
    int? totalCount,
    bool? isRefreshing,
    bool? isLoadingMore,
    String? searchQuery,
    BudidayaIkanReportStatus? selectedStatus,
    bool clearSelectedStatus = false,
    BudidayaIkanConditionStatus? selectedCondition,
    bool clearSelectedCondition = false,
    BudidayaIkanFishType? selectedFishType,
    bool clearSelectedFishType = false,
    String? selectedDistrictId,
    String? selectedDistrictName,
    bool clearSelectedDistrict = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? loadMoreErrorMessage,
    bool clearLoadMoreError = false,
  }) {
    return JagaBudidayaIkanListState(
      status: status ?? this.status,
      reports: reports ?? this.reports,
      summary: summary ?? this.summary,
      availableDistricts: availableDistricts ?? this.availableDistricts,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      totalCount: totalCount ?? this.totalCount,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedStatus: clearSelectedStatus
          ? null
          : (selectedStatus ?? this.selectedStatus),
      selectedCondition: clearSelectedCondition
          ? null
          : (selectedCondition ?? this.selectedCondition),
      selectedFishType: clearSelectedFishType
          ? null
          : (selectedFishType ?? this.selectedFishType),
      selectedDistrictId: clearSelectedDistrict
          ? null
          : (selectedDistrictId ?? this.selectedDistrictId),
      selectedDistrictName: clearSelectedDistrict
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
    availableDistricts,
    currentPage,
    lastPage,
    totalCount,
    isRefreshing,
    isLoadingMore,
    searchQuery,
    selectedStatus,
    selectedCondition,
    selectedFishType,
    selectedDistrictId,
    selectedDistrictName,
    errorMessage,
    loadMoreErrorMessage,
  ];
}
