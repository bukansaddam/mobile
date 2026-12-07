import 'dart:async';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/create_pip_complaint_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_complaint_detail_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_complaints_usecase.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'pip_complaint_event.dart';
part 'pip_complaint_state.dart';

class PipComplaintBloc extends Bloc<PipComplaintEvent, PipComplaintState> {
  static const int _defaultPerPage = 20;

  final GetPipComplaintsUsecase getComplaints;
  final GetPipComplaintDetailUsecase getComplaintDetail;
  final CreatePipComplaintUsecase createComplaint;
  int _requestGeneration = 0;

  PipComplaintBloc({
    required this.getComplaints,
    required this.getComplaintDetail,
    required this.createComplaint,
  }) : super(const PipComplaintInitial()) {
    on<LoadPipComplaintsEvent>(_onLoad);
    on<FilterPipComplaintsEvent>(_onFilter);
    on<SearchPipComplaintsEvent>(_onSearch);
    on<ApplyPipComplaintFilterEvent>(_onApplyFilter);
    on<LoadMorePipComplaintsEvent>(_onLoadMore);
    on<LoadPipComplaintDetailEvent>(_onLoadDetail);
    on<CreatePipComplaintEvent>(_onCreate);
  }

  Future<void> _onLoad(
    LoadPipComplaintsEvent event,
    Emitter<PipComplaintState> emit,
  ) async {
    try {
      final current = state;
      final previousFilter = current is PipComplaintLoaded
          ? current.activeFilter
          : null;
      final previousCategory = current is PipComplaintLoaded
          ? current.categoryFilter
          : null;
      final previousQuery = current is PipComplaintLoaded
          ? current.searchQuery
          : '';
      if (current is PipComplaintInitial || current is PipComplaintError) {
        emit(const PipComplaintLoading());
      }

      final generation = ++_requestGeneration;
      final result = await getComplaints(
        status: previousFilter,
        category: previousCategory,
        search: previousQuery.isEmpty ? null : previousQuery,
        page: 1,
        perPage: _defaultPerPage,
      );
      if (generation != _requestGeneration) return;
      result.fold(
        (failure) {
          if (current is PipComplaintLoaded) {
            emit(
              current.copyWith(
                isFiltering: false,
                errorMessage: failure.message,
                clearCreatedTicket: true,
              ),
            );
          } else {
            emit(PipComplaintError(failure.message));
          }
        },
        (page) => emit(
          PipComplaintLoaded.fromPage(
            page: page,
            activeFilter: previousFilter,
            categoryFilter: previousCategory,
            searchQuery: previousQuery,
            selectedDetail: current is PipComplaintLoaded
                ? current.selectedDetail
                : null,
          ),
        ),
      );
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }

  Future<void> _onFilter(
    FilterPipComplaintsEvent event,
    Emitter<PipComplaintState> emit,
  ) async {
    final current = state;
    if (current is! PipComplaintLoaded) return;
    if (current.activeFilter == event.filter) return;

    await _fetchWithCriteria(
      emit: emit,
      current: current,
      status: event.filter,
      category: current.categoryFilter,
      searchQuery: current.searchQuery,
    );
  }

  Future<void> _onSearch(
    SearchPipComplaintsEvent event,
    Emitter<PipComplaintState> emit,
  ) async {
    final current = state;
    if (current is! PipComplaintLoaded) return;
    final trimmed = event.query.trim();
    if (current.searchQuery == trimmed) return;

    await _fetchWithCriteria(
      emit: emit,
      current: current,
      status: current.activeFilter,
      category: current.categoryFilter,
      searchQuery: trimmed,
    );
  }

  Future<void> _onApplyFilter(
    ApplyPipComplaintFilterEvent event,
    Emitter<PipComplaintState> emit,
  ) async {
    final current = state;
    if (current is! PipComplaintLoaded) return;
    if (current.activeFilter == event.status &&
        current.categoryFilter == event.category) {
      return;
    }

    await _fetchWithCriteria(
      emit: emit,
      current: current,
      status: event.status,
      category: event.category,
      searchQuery: current.searchQuery,
    );
  }

  Future<void> _fetchWithCriteria({
    required Emitter<PipComplaintState> emit,
    required PipComplaintLoaded current,
    required PipComplaintStatus? status,
    required PipComplaintCategory? category,
    required String searchQuery,
  }) async {
    final generation = ++_requestGeneration;
    final pendingState = current.copyWith(
      activeFilter: status,
      clearActiveFilter: status == null,
      categoryFilter: category,
      clearCategoryFilter: category == null,
      searchQuery: searchQuery,
      isFiltering: true,
      clearErrorMessage: true,
      clearLoadMoreError: true,
    );
    emit(pendingState);

    final result = await getComplaints(
      status: status,
      category: category,
      search: searchQuery.isEmpty ? null : searchQuery,
      page: 1,
      perPage: _defaultPerPage,
    );
    if (generation != _requestGeneration) return;

    result.fold(
      (failure) => emit(
        pendingState.copyWith(
          isFiltering: false,
          errorMessage: failure.message,
          clearCreatedTicket: true,
        ),
      ),
      (page) => emit(
        PipComplaintLoaded.fromPage(
          page: page,
          activeFilter: status,
          categoryFilter: category,
          searchQuery: searchQuery,
          selectedDetail: current.selectedDetail,
        ),
      ),
    );
  }

  Future<void> _onLoadMore(
    LoadMorePipComplaintsEvent event,
    Emitter<PipComplaintState> emit,
  ) async {
    final current = state;
    if (current is! PipComplaintLoaded) return;
    if (current.isLoadingMore || current.isFiltering || !current.hasMore) {
      return;
    }

    final generation = _requestGeneration;
    emit(current.copyWith(isLoadingMore: true, clearLoadMoreError: true));

    final result = await getComplaints(
      status: current.activeFilter,
      category: current.categoryFilter,
      search: current.searchQuery.isEmpty ? null : current.searchQuery,
      page: current.currentPage + 1,
      perPage: _defaultPerPage,
    );
    if (generation != _requestGeneration) return;
    result.fold(
      (failure) => emit(
        current.copyWith(isLoadingMore: false, loadMoreError: failure.message),
      ),
      (nextPage) {
        final merged = List<PipComplaintTicket>.unmodifiable([
          ...current.items,
          ...nextPage.items,
        ]);
        emit(
          current.copyWith(
            summary: nextPage.summary,
            items: merged,
            currentPage: nextPage.currentPage,
            hasMore: nextPage.hasMore,
            isLoadingMore: false,
            clearLoadMoreError: true,
          ),
        );
      },
    );
  }

  Future<void> _onLoadDetail(
    LoadPipComplaintDetailEvent event,
    Emitter<PipComplaintState> emit,
  ) async {
    try {
      final current = state;
      if (current is PipComplaintLoaded) {
        emit(current.copyWith(isLoadingDetail: true, clearDetailError: true));
      }

      final result = await getComplaintDetail(event.id);
      final latest = state;
      result.fold(
        (failure) {
          if (latest is PipComplaintLoaded) {
            emit(
              latest.copyWith(
                isLoadingDetail: false,
                detailError: failure.message,
              ),
            );
          }
        },
        (detail) {
          if (latest is PipComplaintLoaded) {
            final updatedItems = latest.items
                .map((item) => item.id == detail.id ? detail : item)
                .toList(growable: false);
            emit(
              latest.copyWith(
                items: updatedItems,
                selectedDetail: detail,
                isLoadingDetail: false,
                clearDetailError: true,
              ),
            );
          }
        },
      );
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }

  Future<void> _onCreate(
    CreatePipComplaintEvent event,
    Emitter<PipComplaintState> emit,
  ) async {
    final current = state;
    final previousSummary = current is PipComplaintLoaded
        ? current.summary
        : const PipComplaintSummary.empty();
    final previousItems = current is PipComplaintLoaded
        ? current.items
        : const <PipComplaintTicket>[];
    final previousFilter = current is PipComplaintLoaded
        ? current.activeFilter
        : null;
    final previousCategory = current is PipComplaintLoaded
        ? current.categoryFilter
        : null;
    final previousQuery = current is PipComplaintLoaded
        ? current.searchQuery
        : '';

    if (current is PipComplaintLoaded) {
      if (current.isSubmitting) return;
      emit(
        current.copyWith(
          isSubmitting: true,
          clearCreatedTicket: true,
          clearErrorMessage: true,
          fieldErrors: const {},
        ),
      );
    }

    final result = await createComplaint(
      category: event.category,
      title: event.title,
      description: event.description,
      phoneNumber: event.phoneNumber,
      attachmentPath: event.attachmentPath,
      studentSummary: event.studentSummary,
    );

    await result.fold(
      (failure) async {
        final fieldErrors = failure is ValidationFailure
            ? {
                for (final e in failure.fieldErrors.entries)
                  if (e.value.isNotEmpty) e.key: e.value.first,
              }
            : const <String, String>{};
        emit(
          PipComplaintLoaded(
            summary: previousSummary,
            items: previousItems,
            activeFilter: previousFilter,
            categoryFilter: previousCategory,
            searchQuery: previousQuery,
            currentPage: current is PipComplaintLoaded
                ? current.currentPage
                : 1,
            hasMore: current is PipComplaintLoaded ? current.hasMore : false,
            isSubmitting: false,
            errorMessage: failure.message,
            fieldErrors: fieldErrors,
          ),
        );
      },
      (createdTicket) async {
        final generation = ++_requestGeneration;
        final refreshed = await getComplaints(
          status: previousFilter,
          category: previousCategory,
          search: previousQuery.isEmpty ? null : previousQuery,
          page: 1,
          perPage: _defaultPerPage,
        );
        if (generation != _requestGeneration) return;
        refreshed.fold(
          (_) => emit(
            PipComplaintLoaded(
              summary: PipComplaintSummary(
                total: previousSummary.total + 1,
                openCount: previousSummary.openCount + 1,
                completedCount: previousSummary.completedCount,
              ),
              items: [createdTicket, ...previousItems],
              activeFilter: previousFilter,
              categoryFilter: previousCategory,
              searchQuery: previousQuery,
              createdTicket: createdTicket,
            ),
          ),
          (page) => emit(
            PipComplaintLoaded.fromPage(
              page: page,
              activeFilter: previousFilter,
              categoryFilter: previousCategory,
              searchQuery: previousQuery,
              createdTicket: createdTicket,
            ),
          ),
        );
      },
    );
  }
}
