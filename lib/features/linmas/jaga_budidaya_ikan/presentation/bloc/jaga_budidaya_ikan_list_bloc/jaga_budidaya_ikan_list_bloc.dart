import 'package:akar/core/bloc/bloc_transformers.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/get_my_budidaya_ikan_reports_usecase.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'jaga_budidaya_ikan_list_event.dart';
part 'jaga_budidaya_ikan_list_state.dart';

class JagaBudidayaIkanListBloc
    extends Bloc<JagaBudidayaIkanListEvent, JagaBudidayaIkanListState> {
  static const int _defaultPerPage = 10;

  final GetMyBudidayaIkanReportsUseCase _getMyReports;

  JagaBudidayaIkanListBloc({required GetMyBudidayaIkanReportsUseCase getMyReports})
    : _getMyReports = getMyReports,
      super(const JagaBudidayaIkanListState()) {
    on<FetchBudidayaIkanReportsEvent>(_onFetch);
    on<LoadMoreBudidayaIkanReportsEvent>(
      _onLoadMore,
      transformer: droppableTransformer(),
    );
    on<SearchBudidayaIkanReportsEvent>(_onSearch);
    on<ApplyBudidayaIkanFilterEvent>(_onApplyFilter);
    on<ResetBudidayaIkanFilterEvent>(_onResetFilter);
  }

  Future<void> _onFetch(
    FetchBudidayaIkanReportsEvent event,
    Emitter<JagaBudidayaIkanListState> emit,
  ) async {
    final hasExisting = state.reports.isNotEmpty;
    if (event.isRefresh && hasExisting) {
      emit(state.copyWith(isRefreshing: true, clearErrorMessage: true));
    } else {
      emit(
        state.copyWith(
          status: JagaBudidayaIkanListStatus.loading,
          clearErrorMessage: true,
          clearLoadMoreError: true,
        ),
      );
    }

    final result = await _getMyReports(
      page: 1,
      perPage: _defaultPerPage,
      status: state.selectedStatus,
      condition: state.selectedCondition,
      fishType: state.selectedFishType,
      districtId: state.selectedDistrictId,
      search: state.searchQuery.trim().isEmpty ? null : state.searchQuery.trim(),
    );

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: hasExisting && event.isRefresh
                ? JagaBudidayaIkanListStatus.loaded
                : JagaBudidayaIkanListStatus.failure,
            isRefreshing: false,
            errorMessage: failure.message,
          ),
        );
      },
      (pageData) {
        emit(
          state.copyWith(
            status: JagaBudidayaIkanListStatus.loaded,
            reports: pageData.items,
            summary: pageData.summary,
            availableDistricts: _mergeDistricts(
              state.availableDistricts,
              pageData.items,
            ),
            currentPage: pageData.currentPage,
            lastPage: pageData.lastPage,
            totalCount: pageData.total,
            isRefreshing: false,
            clearErrorMessage: true,
            clearLoadMoreError: true,
          ),
        );
      },
    );
  }

  Future<void> _onLoadMore(
    LoadMoreBudidayaIkanReportsEvent event,
    Emitter<JagaBudidayaIkanListState> emit,
  ) async {
    if (state.isLoadingMore || state.isRefreshing || !state.hasNextPage) return;

    emit(state.copyWith(isLoadingMore: true, clearLoadMoreError: true));
    final result = await _getMyReports(
      page: state.currentPage + 1,
      perPage: _defaultPerPage,
      status: state.selectedStatus,
      condition: state.selectedCondition,
      fishType: state.selectedFishType,
      districtId: state.selectedDistrictId,
      search: state.searchQuery.trim().isEmpty ? null : state.searchQuery.trim(),
    );

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            isLoadingMore: false,
            loadMoreErrorMessage: failure.message,
          ),
        );
      },
      (pageData) {
        final merged = [...state.reports, ...pageData.items];
        emit(
          state.copyWith(
            status: JagaBudidayaIkanListStatus.loaded,
            reports: merged,
            summary: pageData.summary,
            availableDistricts: _mergeDistricts(
              state.availableDistricts,
              pageData.items,
            ),
            currentPage: pageData.currentPage,
            lastPage: pageData.lastPage,
            totalCount: pageData.total,
            isLoadingMore: false,
            clearLoadMoreError: true,
          ),
        );
      },
    );
  }

  Future<void> _onSearch(
    SearchBudidayaIkanReportsEvent event,
    Emitter<JagaBudidayaIkanListState> emit,
  ) async {
    emit(state.copyWith(searchQuery: event.query));
    add(const FetchBudidayaIkanReportsEvent());
  }

  Future<void> _onApplyFilter(
    ApplyBudidayaIkanFilterEvent event,
    Emitter<JagaBudidayaIkanListState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedStatus: event.status,
        clearSelectedStatus: event.status == null,
        selectedCondition: event.condition,
        clearSelectedCondition: event.condition == null,
        selectedFishType: event.fishType,
        clearSelectedFishType: event.fishType == null,
        selectedDistrictId: event.districtId,
        selectedDistrictName: event.districtName,
        clearSelectedDistrict: event.districtId == null,
      ),
    );
    add(const FetchBudidayaIkanReportsEvent());
  }

  Future<void> _onResetFilter(
    ResetBudidayaIkanFilterEvent event,
    Emitter<JagaBudidayaIkanListState> emit,
  ) async {
    emit(
      state.copyWith(
        searchQuery: '',
        clearSelectedStatus: true,
        clearSelectedCondition: true,
        clearSelectedFishType: true,
        clearSelectedDistrict: true,
      ),
    );
    add(const FetchBudidayaIkanReportsEvent());
  }

  Map<String, String> _mergeDistricts(
    Map<String, String> existing,
    List<BudidayaIkanReportEntity> items,
  ) {
    final next = Map<String, String>.from(existing);
    for (final item in items) {
      final id = item.districtId?.trim() ?? '';
      final name = item.districtName.trim();
      if (id.isNotEmpty && name.isNotEmpty) {
        next[id] = name;
      }
    }
    return next;
  }
}
