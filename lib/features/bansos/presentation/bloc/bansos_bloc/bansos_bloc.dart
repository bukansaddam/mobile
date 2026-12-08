import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/idempotency_key_generator.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/core/offline/offline_sync_coordinator.dart';
import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';
import 'package:akar/features/bansos/domain/usecases/bansos_usecases.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'bansos_event.dart';
part 'bansos_state.dart';

class BansosBloc extends Bloc<BansosEvent, BansosState> {
  final GetBansosProgramsUsecase _getProgramsUsecase;
  final GetBansosProgramDetailUsecase _getProgramDetailUsecase;
  final SearchBansosGiversUsecase _searchGiversUsecase;
  final SubmitBansosReceiptUsecase _submitReceiptUsecase;
  final UpdateBansosReceiptUsecase _updateReceiptUsecase;
  final DeleteBansosReceiptUsecase _deleteReceiptUsecase;
  final OfflineQueueLocalDatasource _queueDatasource;
  final OfflineSyncCoordinator _syncCoordinator;

  BansosBloc({
    required GetBansosProgramsUsecase getProgramsUsecase,
    required GetBansosProgramDetailUsecase getProgramDetailUsecase,
    required SearchBansosGiversUsecase searchGiversUsecase,
    required SubmitBansosReceiptUsecase submitReceiptUsecase,
    required UpdateBansosReceiptUsecase updateReceiptUsecase,
    required DeleteBansosReceiptUsecase deleteReceiptUsecase,
    required OfflineQueueLocalDatasource queueDatasource,
    required OfflineSyncCoordinator syncCoordinator,
  })  : _getProgramsUsecase = getProgramsUsecase,
        _getProgramDetailUsecase = getProgramDetailUsecase,
        _searchGiversUsecase = searchGiversUsecase,
        _submitReceiptUsecase = submitReceiptUsecase,
        _updateReceiptUsecase = updateReceiptUsecase,
        _deleteReceiptUsecase = deleteReceiptUsecase,
        _queueDatasource = queueDatasource,
        _syncCoordinator = syncCoordinator,
        super(const BansosState()) {
    on<FetchBansosProgramsEvent>(_onFetchPrograms);
    on<LoadMoreBansosProgramsEvent>(_onLoadMorePrograms);
    on<SearchBansosProgramsEvent>(_onSearchPrograms);
    on<FilterBansosProgramsEvent>(_onFilterPrograms);
    on<FetchBansosProgramDetailEvent>(_onFetchDetail);
    on<SearchBansosGiversEvent>(_onSearchGivers);
    on<SubmitBansosReceiptEvent>(_onSubmitReceipt);
    on<UpdateBansosReceiptEvent>(_onUpdateReceipt);
    on<DeleteBansosReceiptEvent>(_onDeleteReceipt);
    on<DeleteLocalQueuedBansosEvent>(_onDeleteLocalQueued);
    on<SyncPendingBansosEvent>(_onSyncPending);
    on<ResetBansosSubmitStateEvent>(_onResetSubmitState);
  }

  Future<List<OfflineQueueItem>> _loadQueueItems(String userId) async {
    try {
      final all = await _queueDatasource.getPending(userId);
      return all
          .where((item) => item.featureType == OfflineFeatureType.bansos)
          .toList();
    } catch (e, s) {
      AppLogger.w('[BANSOS_BLOC] Failed reading local queue: $e', e, s);
      return const [];
    }
  }

  List<BansosProgramEntity> _mergeQueueIntoPrograms(
    List<BansosProgramEntity> programs,
    List<OfflineQueueItem> queueItems,
  ) {
    if (queueItems.isEmpty) return programs;
    final queuedIds = queueItems
        .map((e) => (e.payload['program_id'] as num?)?.toInt())
        .whereType<int>()
        .toSet();
    return programs.map((p) {
      if (queuedIds.contains(p.id)) {
        return p.copyWith(myReceiptStatus: BansosReceiptStatus.localQueued);
      }
      return p;
    }).toList();
  }

  Future<void> _onFetchPrograms(
    FetchBansosProgramsEvent event,
    Emitter<BansosState> emit,
  ) async {
    final preserveSubmitError = state.submitStatus == BansosSubmitStatus.failure;
    if (!event.isRefresh) {
      emit(
        state.copyWith(
          listStatus: BansosLoadStatus.loading,
          clearError: !preserveSubmitError,
        ),
      );
    }

    final queueItems = await _loadQueueItems(event.userId);
    final result = await _getProgramsUsecase(
      userId: event.userId,
      page: 1,
      search: state.searchQuery,
      reportStatus: state.statusFilter,
      sortBy: state.sortBy,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(
          listStatus: BansosLoadStatus.failure,
          pendingQueueItems: queueItems,
          errorMessage: failure.message,
        ),
      ),
      (paginated) => emit(
        state.copyWith(
          listStatus: BansosLoadStatus.loaded,
          programs: _mergeQueueIntoPrograms(paginated.items, queueItems),
          pendingQueueItems: queueItems,
          currentPage: paginated.currentPage,
          hasMore: paginated.hasMore,
          clearError: !preserveSubmitError,
        ),
      ),
    );
  }

  Future<void> _onLoadMorePrograms(
    LoadMoreBansosProgramsEvent event,
    Emitter<BansosState> emit,
  ) async {
    if (!state.hasMore || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true));

    final nextPage = state.currentPage + 1;
    final result = await _getProgramsUsecase(
      userId: event.userId,
      page: nextPage,
      search: state.searchQuery,
      reportStatus: state.statusFilter,
      sortBy: state.sortBy,
    );

    result.fold(
      (failure) => emit(
        state.copyWith(isLoadingMore: false, errorMessage: failure.message),
      ),
      (paginated) {
        final mergedNew = _mergeQueueIntoPrograms(
          paginated.items,
          state.pendingQueueItems,
        );
        emit(
          state.copyWith(
            isLoadingMore: false,
            programs: [...state.programs, ...mergedNew],
            currentPage: paginated.currentPage,
            hasMore: paginated.hasMore,
          ),
        );
      },
    );
  }

  Future<void> _onSearchPrograms(
    SearchBansosProgramsEvent event,
    Emitter<BansosState> emit,
  ) async {
    emit(state.copyWith(searchQuery: event.query));
    add(FetchBansosProgramsEvent(userId: event.userId));
  }

  Future<void> _onFilterPrograms(
    FilterBansosProgramsEvent event,
    Emitter<BansosState> emit,
  ) async {
    emit(
      state.copyWith(
        statusFilter: event.statusFilter,
        clearStatusFilter: event.statusFilter == null,
        sortBy: event.sortBy,
      ),
    );
    add(FetchBansosProgramsEvent(userId: event.userId));
  }

  Future<void> _onFetchDetail(
    FetchBansosProgramDetailEvent event,
    Emitter<BansosState> emit,
  ) async {
    final preserveSubmitError = state.submitStatus == BansosSubmitStatus.failure;
    emit(
      state.copyWith(
        detailStatus: BansosLoadStatus.loading,
        clearError: !preserveSubmitError,
      ),
    );
    final queueItems = await _loadQueueItems(event.userId);
    final result = await _getProgramDetailUsecase(event.programId);

    result.fold(
      (failure) => emit(
        state.copyWith(
          detailStatus: BansosLoadStatus.failure,
          pendingQueueItems: queueItems,
          errorMessage: failure.message,
        ),
      ),
      (program) {
        final merged = _mergeQueueIntoPrograms([program], queueItems).first;
        emit(
          state.copyWith(
            detailStatus: BansosLoadStatus.loaded,
            selectedProgram: merged,
            pendingQueueItems: queueItems,
            clearError: !preserveSubmitError,
          ),
        );
      },
    );
  }

  Future<void> _onSearchGivers(
    SearchBansosGiversEvent event,
    Emitter<BansosState> emit,
  ) async {
    emit(state.copyWith(giverSearchStatus: BansosLoadStatus.loading));
    final result = await _searchGiversUsecase(
      isOfficer: event.isOfficer,
      programId: event.programId,
      tier: event.tier,
      query: event.query,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          giverSearchStatus: BansosLoadStatus.failure,
          giverOptions: const [],
        ),
      ),
      (options) => emit(
        state.copyWith(
          giverSearchStatus: BansosLoadStatus.loaded,
          giverOptions: options,
        ),
      ),
    );
  }

  Future<void> _onSubmitReceipt(
    SubmitBansosReceiptEvent event,
    Emitter<BansosState> emit,
  ) async {
    emit(
      state.copyWith(
        submitStatus: BansosSubmitStatus.submitting,
        fieldErrors: const {},
        clearError: true,
        clearActionMessage: true,
      ),
    );

    final idempotencyKey = generateIdempotencyKey();
    final capturedAt = DateTime.now().toIso8601String();

    final result = await _submitReceiptUsecase(
      programId: event.programId,
      attachmentPaths: event.attachmentPaths,
      receivedDate: event.receivedDate,
      capturedAt: capturedAt,
      giverTier: event.giverTier,
      giverId: event.giverId,
      giverCode: event.giverCode,
      giverName: event.giverName,
      notes: event.notes,
      latitude: event.latitude,
      longitude: event.longitude,
      idempotencyKey: idempotencyKey,
    );

    await result.fold(
      (failure) async {
        if (failure is NetworkFailure) {
          try {
            await _queueDatasource.enqueue(
              userId: event.userId,
              featureType: OfflineFeatureType.bansos,
              clientRequestId: idempotencyKey,
              attachmentFieldKey: 'files[]',
              attachments: event.attachmentPaths.map(File.new).toList(),
              payload: {
                'program_id': event.programId,
                'program_title': event.programTitle,
                'received_date': event.receivedDate,
                'captured_at': capturedAt,
                'giver_tier': event.giverTier.apiCode,
                if (event.giverId != null) 'giver_id': event.giverId,
                if (event.giverCode != null) 'giver_code': event.giverCode,
                'giver_name': event.giverName,
                if (event.notes != null) 'notes': event.notes,
                if (event.latitude != null) 'latitude': event.latitude,
                if (event.longitude != null) 'longitude': event.longitude,
              },
            );
            final queueItems = await _loadQueueItems(event.userId);
            emit(
              state.copyWith(
                submitStatus: BansosSubmitStatus.queuedOffline,
                pendingQueueItems: queueItems,
                programs: _mergeQueueIntoPrograms(state.programs, queueItems),
                actionMessage:
                    'Koneksi terputus. Laporan disimpan di antrean offline dan akan dikirim otomatis.',
              ),
            );
          } catch (e) {
            emit(
              state.copyWith(
                submitStatus: BansosSubmitStatus.failure,
                errorMessage: e.toString(),
              ),
            );
          }
          return;
        }

        if (failure is ValidationFailure) {
          emit(
            state.copyWith(
              submitStatus: BansosSubmitStatus.failure,
              fieldErrors: failure.fieldErrors,
              errorMessage: failure.message,
            ),
          );
          return;
        }

        if (failure.statusCode == 409) {
          add(
            FetchBansosProgramDetailEvent(
              userId: event.userId,
              programId: event.programId,
            ),
          );
          add(FetchBansosProgramsEvent(userId: event.userId, isRefresh: true));
        }

        emit(
          state.copyWith(
            submitStatus: BansosSubmitStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (receipt) async {
        add(
          FetchBansosProgramDetailEvent(
            userId: event.userId,
            programId: event.programId,
          ),
        );
        add(FetchBansosProgramsEvent(userId: event.userId, isRefresh: true));
        emit(
          state.copyWith(
            submitStatus: BansosSubmitStatus.success,
            actionMessage: 'Laporan penerimaan bansos berhasil dikirim.',
          ),
        );
      },
    );
  }

  Future<void> _onUpdateReceipt(
    UpdateBansosReceiptEvent event,
    Emitter<BansosState> emit,
  ) async {
    emit(
      state.copyWith(
        submitStatus: BansosSubmitStatus.submitting,
        fieldErrors: const {},
        clearError: true,
        clearActionMessage: true,
      ),
    );

    final result = await _updateReceiptUsecase(
      receiptId: event.receiptId,
      newAttachmentPaths: event.newAttachmentPaths,
      removedAttachmentIds: event.removedAttachmentIds,
      receivedDate: event.receivedDate,
      giverTier: event.giverTier,
      giverId: event.giverId,
      giverCode: event.giverCode,
      giverName: event.giverName,
      notes: event.notes,
      latitude: event.latitude,
      longitude: event.longitude,
    );

    result.fold(
      (failure) {
        if (failure.statusCode == 409) {
          add(
            FetchBansosProgramDetailEvent(
              userId: event.userId,
              programId: event.programId,
            ),
          );
          add(FetchBansosProgramsEvent(userId: event.userId, isRefresh: true));
        }
        emit(
          state.copyWith(
            submitStatus: BansosSubmitStatus.failure,
            fieldErrors:
                failure is ValidationFailure ? failure.fieldErrors : const {},
            errorMessage: failure.message,
          ),
        );
      },
      (_) {
        add(
          FetchBansosProgramDetailEvent(
            userId: event.userId,
            programId: event.programId,
          ),
        );
        add(FetchBansosProgramsEvent(userId: event.userId, isRefresh: true));
        emit(
          state.copyWith(
            submitStatus: BansosSubmitStatus.success,
            actionMessage: 'Laporan penerimaan bansos berhasil diperbarui.',
          ),
        );
      },
    );
  }

  Future<void> _onDeleteReceipt(
    DeleteBansosReceiptEvent event,
    Emitter<BansosState> emit,
  ) async {
    emit(
      state.copyWith(
        submitStatus: BansosSubmitStatus.submitting,
        clearError: true,
        clearActionMessage: true,
      ),
    );

    final result = await _deleteReceiptUsecase(event.receiptId);
    result.fold(
      (failure) {
        if (failure.statusCode == 409) {
          add(
            FetchBansosProgramDetailEvent(
              userId: event.userId,
              programId: event.programId,
            ),
          );
          add(FetchBansosProgramsEvent(userId: event.userId, isRefresh: true));
        }
        emit(
          state.copyWith(
            submitStatus: BansosSubmitStatus.failure,
            errorMessage: failure.message,
          ),
        );
      },
      (_) {
        add(
          FetchBansosProgramDetailEvent(
            userId: event.userId,
            programId: event.programId,
          ),
        );
        add(FetchBansosProgramsEvent(userId: event.userId, isRefresh: true));
        emit(
          state.copyWith(
            submitStatus: BansosSubmitStatus.success,
            actionMessage: 'Laporan penerimaan bansos berhasil dihapus.',
          ),
        );
      },
    );
  }

  Future<void> _onDeleteLocalQueued(
    DeleteLocalQueuedBansosEvent event,
    Emitter<BansosState> emit,
  ) async {
    await _queueDatasource.remove(event.queueItemId);
    final queueItems = await _loadQueueItems(event.userId);
    emit(
      state.copyWith(
        pendingQueueItems: queueItems,
        submitStatus: BansosSubmitStatus.success,
        actionMessage: 'Antrean laporan lokal dibatalkan.',
      ),
    );
    add(FetchBansosProgramsEvent(userId: event.userId, isRefresh: true));
  }

  Future<void> _onSyncPending(
    SyncPendingBansosEvent event,
    Emitter<BansosState> emit,
  ) async {
    await _syncCoordinator.syncNow();
    add(FetchBansosProgramsEvent(userId: event.userId, isRefresh: true));
  }

  void _onResetSubmitState(
    ResetBansosSubmitStateEvent event,
    Emitter<BansosState> emit,
  ) {
    emit(
      state.copyWith(
        submitStatus: BansosSubmitStatus.idle,
        fieldErrors: const {},
        clearError: true,
        clearActionMessage: true,
      ),
    );
  }
}
