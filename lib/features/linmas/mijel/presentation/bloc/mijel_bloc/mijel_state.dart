part of 'mijel_bloc.dart';

enum MijelListStatus { initial, loading, loaded, failure }

enum MijelActionStatus { idle, submitting, success, queuedOffline, failure }

class MijelState extends Equatable {
  final MijelListStatus listStatus;
  final List<MijelDepositEntity> deposits;
  final MijelSummaryEntity summary;
  final int currentPage;
  final int lastPage;
  final int totalCount;
  final bool isRefreshing;
  final bool isLoadingMore;
  final String? errorMessage;
  final String? loadMoreErrorMessage;

  final MijelSortBy sortBy;
  final MijelSortDirection sortDirection;
  final int? selectedLocationId;
  final String? selectedLocationName;

  final List<MijelLocationEntity> locations;
  final bool isLoadingLocations;
  final double? defaultPricePerLiter;
  final double? userLatitude;
  final double? userLongitude;

  final MijelActionStatus actionStatus;
  final String? actionMessage;
  final Map<String, List<String>> fieldErrors;
  final bool lastConflictDetected;

  final MijelSummaryEntity analisisSummary;
  final bool isLoadingAnalisis;
  final String? analisisErrorMessage;

  const MijelState({
    this.listStatus = MijelListStatus.initial,
    this.deposits = const [],
    this.summary = MijelSummaryEntity.empty,
    this.currentPage = 1,
    this.lastPage = 1,
    this.totalCount = 0,
    this.isRefreshing = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.loadMoreErrorMessage,
    this.sortBy = MijelSortBy.date,
    this.sortDirection = MijelSortDirection.desc,
    this.selectedLocationId,
    this.selectedLocationName,
    this.locations = const [],
    this.isLoadingLocations = false,
    this.defaultPricePerLiter,
    this.userLatitude,
    this.userLongitude,
    this.actionStatus = MijelActionStatus.idle,
    this.actionMessage,
    this.fieldErrors = const {},
    this.lastConflictDetected = false,
    this.analisisSummary = MijelSummaryEntity.empty,
    this.isLoadingAnalisis = false,
    this.analisisErrorMessage,
  });

  bool get hasNextPage => currentPage < lastPage;

  bool get hasNarrowingFilter => selectedLocationId != null;

  bool get hasActiveFilter =>
      selectedLocationId != null ||
      sortBy != MijelSortBy.date ||
      sortDirection != MijelSortDirection.desc;

  MijelLocationEntity? get nearestLocation =>
      locations.isEmpty ? null : locations.first;

  /// Menentukan tarif per liter secara dinamis dari server (nol hardcode).
  double? resolvePricePerLiter(MijelLocationEntity? location) {
    return location?.pricePerLiter ??
        defaultPricePerLiter ??
        summary.pricePerLiter;
  }

  MijelState copyWith({
    MijelListStatus? listStatus,
    List<MijelDepositEntity>? deposits,
    MijelSummaryEntity? summary,
    int? currentPage,
    int? lastPage,
    int? totalCount,
    bool? isRefreshing,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? loadMoreErrorMessage,
    bool clearLoadMoreError = false,
    MijelSortBy? sortBy,
    MijelSortDirection? sortDirection,
    int? selectedLocationId,
    String? selectedLocationName,
    bool clearSelectedLocation = false,
    List<MijelLocationEntity>? locations,
    bool? isLoadingLocations,
    double? defaultPricePerLiter,
    double? userLatitude,
    double? userLongitude,
    MijelActionStatus? actionStatus,
    String? actionMessage,
    Map<String, List<String>>? fieldErrors,
    bool? lastConflictDetected,
    bool clearActionFeedback = false,
    MijelSummaryEntity? analisisSummary,
    bool? isLoadingAnalisis,
    String? analisisErrorMessage,
    bool clearAnalisisError = false,
  }) {
    return MijelState(
      listStatus: listStatus ?? this.listStatus,
      deposits: deposits ?? this.deposits,
      summary: summary ?? this.summary,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      totalCount: totalCount ?? this.totalCount,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      loadMoreErrorMessage: clearLoadMoreError
          ? null
          : (loadMoreErrorMessage ?? this.loadMoreErrorMessage),
      sortBy: sortBy ?? this.sortBy,
      sortDirection: sortDirection ?? this.sortDirection,
      selectedLocationId: clearSelectedLocation
          ? null
          : (selectedLocationId ?? this.selectedLocationId),
      selectedLocationName: clearSelectedLocation
          ? null
          : (selectedLocationName ?? this.selectedLocationName),
      locations: locations ?? this.locations,
      isLoadingLocations: isLoadingLocations ?? this.isLoadingLocations,
      defaultPricePerLiter: defaultPricePerLiter ?? this.defaultPricePerLiter,
      userLatitude: userLatitude ?? this.userLatitude,
      userLongitude: userLongitude ?? this.userLongitude,
      actionStatus: actionStatus ?? this.actionStatus,
      actionMessage:
          clearActionFeedback ? null : (actionMessage ?? this.actionMessage),
      fieldErrors:
          clearActionFeedback ? const {} : (fieldErrors ?? this.fieldErrors),
      lastConflictDetected: clearActionFeedback
          ? false
          : (lastConflictDetected ?? this.lastConflictDetected),
      analisisSummary: analisisSummary ?? this.analisisSummary,
      isLoadingAnalisis: isLoadingAnalisis ?? this.isLoadingAnalisis,
      analisisErrorMessage: clearAnalisisError
          ? null
          : (analisisErrorMessage ?? this.analisisErrorMessage),
    );
  }

  @override
  List<Object?> get props => [
    listStatus,
    deposits,
    summary,
    currentPage,
    lastPage,
    totalCount,
    isRefreshing,
    isLoadingMore,
    errorMessage,
    loadMoreErrorMessage,
    sortBy,
    sortDirection,
    selectedLocationId,
    selectedLocationName,
    locations,
    isLoadingLocations,
    defaultPricePerLiter,
    userLatitude,
    userLongitude,
    actionStatus,
    actionMessage,
    fieldErrors,
    lastConflictDetected,
    analisisSummary,
    isLoadingAnalisis,
    analisisErrorMessage,
  ];
}
