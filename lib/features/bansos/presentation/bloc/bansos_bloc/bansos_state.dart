part of 'bansos_bloc.dart';

enum BansosLoadStatus { initial, loading, loaded, failure }

enum BansosSubmitStatus {
  idle,
  submitting,
  success,
  queuedOffline,
  failure,
}

class BansosState extends Equatable {
  final BansosLoadStatus listStatus;
  final List<BansosProgramEntity> programs;
  final List<OfflineQueueItem> pendingQueueItems;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final String searchQuery;
  final BansosReceiptStatus? statusFilter;
  final String sortBy;

  final BansosLoadStatus detailStatus;
  final BansosProgramEntity? selectedProgram;

  final BansosLoadStatus giverSearchStatus;
  final List<BansosGiverOptionEntity> giverOptions;

  final BansosSubmitStatus submitStatus;
  final Map<String, List<String>> fieldErrors;
  final String? errorMessage;
  final String? actionMessage;

  const BansosState({
    this.listStatus = BansosLoadStatus.initial,
    this.programs = const [],
    this.pendingQueueItems = const [],
    this.currentPage = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.statusFilter,
    this.sortBy = 'latest',
    this.detailStatus = BansosLoadStatus.initial,
    this.selectedProgram,
    this.giverSearchStatus = BansosLoadStatus.initial,
    this.giverOptions = const [],
    this.submitStatus = BansosSubmitStatus.idle,
    this.fieldErrors = const {},
    this.errorMessage,
    this.actionMessage,
  });

  OfflineQueueItem? queueItemForProgram(int programId) {
    for (final item in pendingQueueItems) {
      final pid = (item.payload['program_id'] as num?)?.toInt();
      if (pid == programId) return item;
    }
    return null;
  }

  BansosState copyWith({
    BansosLoadStatus? listStatus,
    List<BansosProgramEntity>? programs,
    List<OfflineQueueItem>? pendingQueueItems,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    String? searchQuery,
    BansosReceiptStatus? statusFilter,
    bool clearStatusFilter = false,
    String? sortBy,
    BansosLoadStatus? detailStatus,
    BansosProgramEntity? selectedProgram,
    BansosLoadStatus? giverSearchStatus,
    List<BansosGiverOptionEntity>? giverOptions,
    BansosSubmitStatus? submitStatus,
    Map<String, List<String>>? fieldErrors,
    String? errorMessage,
    bool clearError = false,
    String? actionMessage,
    bool clearActionMessage = false,
  }) {
    return BansosState(
      listStatus: listStatus ?? this.listStatus,
      programs: programs ?? this.programs,
      pendingQueueItems: pendingQueueItems ?? this.pendingQueueItems,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      sortBy: sortBy ?? this.sortBy,
      detailStatus: detailStatus ?? this.detailStatus,
      selectedProgram: selectedProgram ?? this.selectedProgram,
      giverSearchStatus: giverSearchStatus ?? this.giverSearchStatus,
      giverOptions: giverOptions ?? this.giverOptions,
      submitStatus: submitStatus ?? this.submitStatus,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionMessage:
          clearActionMessage ? null : (actionMessage ?? this.actionMessage),
    );
  }

  @override
  List<Object?> get props => [
        listStatus,
        programs,
        pendingQueueItems,
        currentPage,
        hasMore,
        isLoadingMore,
        searchQuery,
        statusFilter,
        sortBy,
        detailStatus,
        selectedProgram,
        giverSearchStatus,
        giverOptions,
        submitStatus,
        fieldErrors,
        errorMessage,
        actionMessage,
      ];
}
