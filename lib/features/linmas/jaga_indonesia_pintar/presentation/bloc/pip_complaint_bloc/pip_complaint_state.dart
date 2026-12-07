part of 'pip_complaint_bloc.dart';

sealed class PipComplaintState extends Equatable {
  const PipComplaintState();

  @override
  List<Object?> get props => const [];
}

class PipComplaintInitial extends PipComplaintState {
  const PipComplaintInitial();
}

class PipComplaintLoading extends PipComplaintState {
  const PipComplaintLoading();
}

class PipComplaintLoaded extends PipComplaintState {
  final PipComplaintSummary summary;
  final List<PipComplaintTicket> items;
  final PipComplaintStatus? activeFilter;
  final PipComplaintCategory? categoryFilter;
  final String searchQuery;
  final int currentPage;
  final bool hasMore;
  final bool isFiltering;
  final bool isLoadingMore;
  final String? loadMoreError;
  final bool isSubmitting;
  final PipComplaintTicket? createdTicket;
  final PipComplaintTicket? selectedDetail;
  final bool isLoadingDetail;
  final String? detailError;
  final String? errorMessage;
  final Map<String, String> fieldErrors;

  const PipComplaintLoaded({
    required this.summary,
    required this.items,
    required this.activeFilter,
    this.categoryFilter,
    this.searchQuery = '',
    this.currentPage = 1,
    this.hasMore = false,
    this.isFiltering = false,
    this.isLoadingMore = false,
    this.loadMoreError,
    this.isSubmitting = false,
    this.createdTicket,
    this.selectedDetail,
    this.isLoadingDetail = false,
    this.detailError,
    this.errorMessage,
    this.fieldErrors = const {},
  });

  factory PipComplaintLoaded.fromPage({
    required PipComplaintPage page,
    required PipComplaintStatus? activeFilter,
    PipComplaintCategory? categoryFilter,
    String searchQuery = '',
    bool isSubmitting = false,
    PipComplaintTicket? createdTicket,
    PipComplaintTicket? selectedDetail,
    String? errorMessage,
    Map<String, String> fieldErrors = const {},
  }) {
    return PipComplaintLoaded(
      summary: page.summary,
      items: page.items,
      activeFilter: activeFilter,
      categoryFilter: categoryFilter,
      searchQuery: searchQuery,
      currentPage: page.currentPage,
      hasMore: page.hasMore,
      isSubmitting: isSubmitting,
      createdTicket: createdTicket,
      selectedDetail: selectedDetail,
      errorMessage: errorMessage,
      fieldErrors: fieldErrors,
    );
  }

  List<PipComplaintTicket> get allTickets => items;

  int get activeFilterCount =>
      (activeFilter != null ? 1 : 0) + (categoryFilter != null ? 1 : 0);

  bool get hasActiveFilter => activeFilterCount > 0;

  List<PipComplaintTicket> get filteredTickets {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    if (activeFilter == null &&
        categoryFilter == null &&
        normalizedQuery.isEmpty) {
      return items;
    }
    return items
        .where((ticket) {
          if (activeFilter != null && ticket.status != activeFilter) {
            return false;
          }
          if (categoryFilter != null && ticket.category != categoryFilter) {
            return false;
          }
          if (normalizedQuery.isNotEmpty) {
            final matchesTitle = ticket.title.toLowerCase().contains(
              normalizedQuery,
            );
            final matchesCode = ticket.ticketCode.toLowerCase().contains(
              normalizedQuery,
            );
            final matchesCategory = ticket.category.label
                .toLowerCase()
                .contains(normalizedQuery);
            if (!matchesTitle && !matchesCode && !matchesCategory) {
              return false;
            }
          }
          return true;
        })
        .toList(growable: false);
  }

  int get totalCount => summary.total;

  int get activeOpenCount => summary.openCount;

  int get completedCount => summary.completedCount;

  PipComplaintLoaded copyWith({
    PipComplaintSummary? summary,
    List<PipComplaintTicket>? items,
    PipComplaintStatus? activeFilter,
    bool clearActiveFilter = false,
    PipComplaintCategory? categoryFilter,
    bool clearCategoryFilter = false,
    String? searchQuery,
    int? currentPage,
    bool? hasMore,
    bool? isFiltering,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
    bool? isSubmitting,
    PipComplaintTicket? createdTicket,
    bool clearCreatedTicket = false,
    PipComplaintTicket? selectedDetail,
    bool clearSelectedDetail = false,
    bool? isLoadingDetail,
    String? detailError,
    bool clearDetailError = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    Map<String, String>? fieldErrors,
  }) {
    return PipComplaintLoaded(
      summary: summary ?? this.summary,
      items: items ?? this.items,
      activeFilter: clearActiveFilter
          ? null
          : (activeFilter ?? this.activeFilter),
      categoryFilter: clearCategoryFilter
          ? null
          : (categoryFilter ?? this.categoryFilter),
      searchQuery: searchQuery ?? this.searchQuery,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isFiltering: isFiltering ?? this.isFiltering,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearLoadMoreError
          ? null
          : (loadMoreError ?? this.loadMoreError),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      createdTicket: clearCreatedTicket
          ? null
          : (createdTicket ?? this.createdTicket),
      selectedDetail: clearSelectedDetail
          ? null
          : (selectedDetail ?? this.selectedDetail),
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      detailError: clearDetailError ? null : (detailError ?? this.detailError),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      fieldErrors: fieldErrors ?? this.fieldErrors,
    );
  }

  @override
  List<Object?> get props => [
    summary,
    items,
    activeFilter,
    categoryFilter,
    searchQuery,
    currentPage,
    hasMore,
    isFiltering,
    isLoadingMore,
    loadMoreError,
    isSubmitting,
    createdTicket,
    selectedDetail,
    isLoadingDetail,
    detailError,
    errorMessage,
    fieldErrors,
  ];
}

class PipComplaintError extends PipComplaintState {
  final String message;

  const PipComplaintError(this.message);

  @override
  List<Object?> get props => [message];
}
