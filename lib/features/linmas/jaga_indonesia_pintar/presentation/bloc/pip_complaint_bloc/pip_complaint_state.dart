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
  final int currentPage;
  final bool hasMore;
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
    this.currentPage = 1,
    this.hasMore = false,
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

  List<PipComplaintTicket> get filteredTickets => items;

  int get totalCount => summary.total;

  int get activeOpenCount => summary.openCount;

  int get completedCount => summary.completedCount;

  PipComplaintLoaded copyWith({
    PipComplaintSummary? summary,
    List<PipComplaintTicket>? items,
    PipComplaintStatus? activeFilter,
    bool clearActiveFilter = false,
    int? currentPage,
    bool? hasMore,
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
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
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
    currentPage,
    hasMore,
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
