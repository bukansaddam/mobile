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

  PipComplaintBloc({
    required this.getComplaints,
    required this.getComplaintDetail,
    required this.createComplaint,
  }) : super(const PipComplaintInitial()) {
    on<LoadPipComplaintsEvent>(_onLoad);
    on<FilterPipComplaintsEvent>(_onFilter);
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
      if (current is PipComplaintInitial || current is PipComplaintError) {
        emit(const PipComplaintLoading());
      }

      final result = await getComplaints(
        status: previousFilter,
        page: 1,
        perPage: _defaultPerPage,
      );
      result.fold(
        (failure) {
          if (current is PipComplaintLoaded) {
            emit(
              current.copyWith(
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

    emit(
      current.copyWith(
        activeFilter: event.filter,
        clearActiveFilter: event.filter == null,
        clearErrorMessage: true,
        clearLoadMoreError: true,
      ),
    );

    final result = await getComplaints(
      status: event.filter,
      page: 1,
      perPage: _defaultPerPage,
    );
    result.fold(
      (failure) => emit(
        current.copyWith(
          errorMessage: failure.message,
          clearCreatedTicket: true,
        ),
      ),
      (page) => emit(
        PipComplaintLoaded.fromPage(
          page: page,
          activeFilter: event.filter,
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
    if (current.isLoadingMore || !current.hasMore) return;

    emit(current.copyWith(isLoadingMore: true, clearLoadMoreError: true));

    final result = await getComplaints(
      status: current.activeFilter,
      page: current.currentPage + 1,
      perPage: _defaultPerPage,
    );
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
        final refreshed = await getComplaints(
          status: previousFilter,
          page: 1,
          perPage: _defaultPerPage,
        );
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
              createdTicket: createdTicket,
            ),
          ),
          (page) => emit(
            PipComplaintLoaded.fromPage(
              page: page,
              activeFilter: previousFilter,
              createdTicket: createdTicket,
            ),
          ),
        );
      },
    );
  }
}
