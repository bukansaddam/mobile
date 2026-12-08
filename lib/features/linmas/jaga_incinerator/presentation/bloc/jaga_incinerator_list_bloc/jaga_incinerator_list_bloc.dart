import 'package:akar/core/bloc/bloc_transformers.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/get_my_incinerator_reports_usecase.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'jaga_incinerator_list_event.dart';
part 'jaga_incinerator_list_state.dart';

class JagaIncineratorListBloc
    extends Bloc<JagaIncineratorListEvent, JagaIncineratorListState> {
  static const int _defaultPerPage = 10;

  final GetMyIncineratorReportsUseCase _getMyReports;

  JagaIncineratorListBloc({required this._getMyReports})
    : super(const JagaIncineratorListState()) {
    on<FetchIncineratorReportsEvent>(_onFetch);
    on<LoadMoreIncineratorReportsEvent>(
      _onLoadMore,
      transformer: droppableTransformer(),
    );
    on<SearchIncineratorReportsEvent>(_onSearch);
    on<ApplyIncineratorFilterEvent>(_onApplyFilter);
    on<ResetIncineratorFilterEvent>(_onResetFilter);
  }

  Future<void> _onFetch(
    FetchIncineratorReportsEvent event,
    Emitter<JagaIncineratorListState> emit,
  ) async {
    final hasExisting = state.reports.isNotEmpty;
    if (event.isRefresh && hasExisting) {
      emit(state.copyWith(isRefreshing: true, clearErrorMessage: true));
    } else {
      emit(
        state.copyWith(
          status: JagaIncineratorListStatus.loading,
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
      districtId: state.selectedDistrictId,
      search: state.searchQuery.trim().isEmpty ? null : state.searchQuery.trim(),
    );

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            status: hasExisting && event.isRefresh
                ? JagaIncineratorListStatus.loaded
                : JagaIncineratorListStatus.failure,
            isRefreshing: false,
            errorMessage: failure.message,
          ),
        );
      },
      (pageData) {
        emit(
          state.copyWith(
            status: JagaIncineratorListStatus.loaded,
            reports: pageData.items,
            summary: pageData.summary,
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
    LoadMoreIncineratorReportsEvent event,
    Emitter<JagaIncineratorListState> emit,
  ) async {
    if (state.isLoadingMore || state.isRefreshing || !state.hasNextPage) return;

    emit(state.copyWith(isLoadingMore: true, clearLoadMoreError: true));
    final result = await _getMyReports(
      page: state.currentPage + 1,
      perPage: _defaultPerPage,
      status: state.selectedStatus,
      condition: state.selectedCondition,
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
        emit(
          state.copyWith(
            reports: [...state.reports, ...pageData.items],
            summary: pageData.summary,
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
    SearchIncineratorReportsEvent event,
    Emitter<JagaIncineratorListState> emit,
  ) async {
    emit(state.copyWith(searchQuery: event.query));
    await _onFetch(const FetchIncineratorReportsEvent(), emit);
  }

  Future<void> _onApplyFilter(
    ApplyIncineratorFilterEvent event,
    Emitter<JagaIncineratorListState> emit,
  ) async {
    emit(
      state.copyWith(
        selectedStatus: event.status,
        clearStatus: event.status == null,
        selectedCondition: event.condition,
        clearCondition: event.condition == null,
        selectedDistrictId: event.districtId,
        selectedDistrictName: event.districtName,
        clearDistrict: event.districtId == null,
      ),
    );
    await _onFetch(const FetchIncineratorReportsEvent(), emit);
  }

  Future<void> _onResetFilter(
    ResetIncineratorFilterEvent event,
    Emitter<JagaIncineratorListState> emit,
  ) async {
    emit(
      state.copyWith(
        searchQuery: '',
        clearStatus: true,
        clearCondition: true,
        clearDistrict: true,
      ),
    );
    await _onFetch(const FetchIncineratorReportsEvent(), emit);
  }
}
