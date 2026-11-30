import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/linmas/activation/data/datasources/activation_pending_report_local_datasource.dart';
import 'package:akar/features/linmas/activation/data/models/pending_activation_report_model.dart';
import 'package:akar/features/linmas/activation/domain/entities/activation_activity.dart';
import 'package:akar/features/linmas/activation/data/mappers/activation_run_mapper.dart';
import 'package:akar/features/linmas/activation/domain/entities/activation_submission_entity.dart';
import 'package:akar/features/linmas/activation/domain/usecases/delete_activation_report_usecase.dart';
import 'package:akar/features/linmas/activation/domain/usecases/get_activation_runs_usecase.dart';
import 'package:akar/features/linmas/activation/domain/usecases/get_activation_submissions_usecase.dart';
import 'package:akar/features/linmas/activation/domain/usecases/submit_activation_report_usecase.dart';
import 'package:akar/features/linmas/activation/domain/usecases/update_activation_report_usecase.dart';
import 'package:akar/utils/app_logger.dart';

part 'activation_event.dart';
part 'activation_state.dart';

class ActivationBloc extends Bloc<ActivationEvent, ActivationState> {
  final GetActivationRunsUsecase getActivationRunsUsecase;
  final GetActivationSubmissionsUsecase getActivationSubmissionsUsecase;
  final SubmitActivationReportUsecase submitActivationReportUsecase;
  final UpdateActivationReportUsecase? updateActivationReportUsecase;
  final DeleteActivationReportUsecase? deleteActivationReportUsecase;
  final ActivationPendingReportLocalDatasource pendingReportStore;
  final OfflineQueueLocalDatasource? offlineQueue;
  final AuthLocalDatasource authLocalDatasource;
  bool _legacyMigrated = false;

  ActivationBloc({
    required this.getActivationRunsUsecase,
    required this.getActivationSubmissionsUsecase,
    required this.submitActivationReportUsecase,
    this.updateActivationReportUsecase,
    this.deleteActivationReportUsecase,
    required this.pendingReportStore,
    this.offlineQueue,
    required this.authLocalDatasource,
  }) : super(const ActivationState()) {
    on<LoadActivationActivitiesEvent>(_onLoadActivities);
    on<LoadActivationSubmissionsEvent>(_onLoadSubmissions);
    on<LoadMoreActivationActivitiesEvent>(_onLoadMoreActivities);
    on<SetActivationSearchQueryEvent>(_onSetSearchQuery);
    on<SetActivationCategoryFilterEvent>(_onSetCategoryFilter);
    on<SetActivationStatusFilterEvent>(_onSetStatusFilter);
    on<SetActivationSortOptionEvent>(_onSetSortOption);
    on<ClearActivationSearchEvent>(_onClearSearch);
    on<ResetActivationFiltersEvent>(_onResetFilters);
    on<AddActivationReportEvent>(_onAddReport);
    on<SubmitActivationReportApiEvent>(_onSubmitApiReport);
    on<UpdateActivationSubmissionApiEvent>(
      _onUpdateSubmission,
      transformer: _droppable(),
    );
    on<DeleteActivationSubmissionApiEvent>(
      _onDeleteSubmission,
      transformer: _droppable(),
    );
    on<SyncPendingReportsEvent>(_onSyncPendingReports);
    on<DeletePendingReportEvent>(_onDeletePendingReport);

    add(const LoadActivationActivitiesEvent());
  }

  Future<void> _onLoadActivities(
    LoadActivationActivitiesEvent event,
    Emitter<ActivationState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, currentPage: 1, hasMore: true));
    final pendingReports = await _visiblePendingReports();

    final result = await getActivationRunsUsecase(page: 1, perPage: 10);
    result.fold(
      (failure) {
        AppLogger.e(
          '[ACTIVATION_BLOC] Load activities failed: ${failure.message}',
        );
        emit(
          state.copyWith(
            activities: const [],
            pendingReports: pendingReports,
            isLoading: false,
            hasMore: false,
          ),
        );
      },
      (runs) {
        final existingReports = {
          for (final activity in state.activities)
            activity.id: activity.reports,
        };
        final apiActivities = runs
            .map((run) => run.toActivity())
            .map(
              (activity) => activity.copyWith(
                reports: existingReports[activity.id] ?? const [],
              ),
            )
            .toList();
        final hasMore = runs.length >= 10;
        emit(
          state.copyWith(
            activities: apiActivities,
            pendingReports: pendingReports,
            isLoading: false,
            currentPage: 1,
            hasMore: hasMore,
          ),
        );
      },
    );
  }

  Future<void> _onLoadSubmissions(
    LoadActivationSubmissionsEvent event,
    Emitter<ActivationState> emit,
  ) async {
    emit(state.copyWith(isLoadingSubmissions: true));

    final result = await getActivationSubmissionsUsecase(
      participantId: event.participantId,
    );

    result.fold(
      (failure) {
        AppLogger.e(
          '[ACTIVATION_BLOC] Load submissions failed: ${failure.message}',
        );
        emit(state.copyWith(isLoadingSubmissions: false));
      },
      (submissions) {
        emit(
          _applySubmissionsForParticipant(
            participantId: event.participantId,
            submissions: submissions,
            isLoadingSubmissions: false,
          ),
        );
      },
    );
  }

  ActivationState _applySubmissionsForParticipant({
    required String participantId,
    required List<ActivationSubmissionEntity> submissions,
    bool? isLoadingSubmissions,
    bool? isMutatingSubmission,
    bool clearSubmissionActionError = false,
    int? targetDone,
    int? totalTarget,
    bool clampCompletedStepsToList = false,
  }) {
    final reports = submissions.map(_toReport).toList();
    final updatedMap = Map<String, List<ActivationSubmissionEntity>>.from(
      state.submissionsByParticipant,
    )..[participantId] = submissions;

    final activities = state.activities.map((activity) {
      if (activity.id != participantId) return activity;
      final newTotal = totalTarget ?? activity.totalSteps;
      var newCompleted = targetDone ?? activity.completedSteps;
      if (clampCompletedStepsToList && newCompleted > submissions.length) {
        newCompleted = submissions.length.clamp(0, newTotal);
      }
      return activity.copyWith(
        reports: reports,
        completedSteps: newCompleted,
        totalSteps: newTotal,
      );
    }).toList();

    return state.copyWith(
      activities: activities,
      submissionsByParticipant: updatedMap,
      isLoadingSubmissions: isLoadingSubmissions,
      isMutatingSubmission: isMutatingSubmission,
      clearSubmissionActionError: clearSubmissionActionError,
    );
  }

  Future<void> _onLoadMoreActivities(
    LoadMoreActivationActivitiesEvent event,
    Emitter<ActivationState> emit,
  ) async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    emit(state.copyWith(isLoadingMore: true));

    final nextPage = state.currentPage + 1;
    final result = await getActivationRunsUsecase(page: nextPage, perPage: 10);
    result.fold(
      (failure) {
        AppLogger.e(
          '[ACTIVATION_BLOC] Load more activities failed: ${failure.message}',
        );
        emit(state.copyWith(isLoadingMore: false));
      },
      (runs) {
        final newActivities = runs.map((run) => run.toActivity()).toList();
        final hasMore = runs.length >= 10;
        final updatedList = List<ActivationActivity>.from(state.activities)
          ..addAll(newActivities);

        emit(
          state.copyWith(
            activities: updatedList,
            currentPage: nextPage,
            hasMore: hasMore,
            isLoadingMore: false,
          ),
        );
      },
    );
  }

  Future<void> _onSubmitApiReport(
    SubmitActivationReportApiEvent event,
    Emitter<ActivationState> emit,
  ) async {
    final result = await submitActivationReportUsecase(
      participantId: event.participantId,
      attachments: event.attachments,
      notes: event.notes,
      receiverNik: event.receiverNik,
      receiverName: event.receiverName,
    );

    if (result.isLeft) {
      final failure = result.left;
      AppLogger.e(
        '[ACTIVATION_BLOC] Submit activation report failed: ${failure.message}',
      );

      // Kegagalan permanen (berkas tidak valid) tidak diantrekan.
      final retryable =
          failure is! ValidationFailure &&
          (failure.statusCode == null || failure.statusCode! >= 500);
      if (retryable && await _enqueueReport(event, emit)) {
        event.onQueued?.call();
        return;
      }

      event.onError?.call(failure.message);
      return;
    }

    final submission = result.right;
    final activities = List<ActivationActivity>.from(state.activities);
    final index = activities.indexWhere((act) => act.id == event.participantId);
    if (index != -1) {
      final old = activities[index];
      final newCompleted =
          submission.targetDone ??
          (old.completedSteps + 1).clamp(0, old.totalSteps);
      final newTotal = submission.totalTarget ?? old.totalSteps;
      final newStatus = (newCompleted >= newTotal)
          ? ActivationStatus.selesai
          : old.status;

      final updatedReports = List<ActivationReport>.from(old.reports)
        ..add(_toReport(submission));

      activities[index] = old.copyWith(
        reports: updatedReports,
        completedSteps: newCompleted,
        totalSteps: newTotal,
        status: newStatus,
      );

      emit(state.copyWith(activities: activities));
    }

    event.onSuccess?.call();
  }

  Future<void> _onUpdateSubmission(
    UpdateActivationSubmissionApiEvent event,
    Emitter<ActivationState> emit,
  ) async {
    if (state.isMutatingSubmission) return;
    final usecase = updateActivationReportUsecase;
    if (usecase == null) {
      const msg = 'Layanan edit laporan belum tersedia';
      emit(state.copyWith(submissionActionError: msg));
      event.onError?.call(msg);
      return;
    }

    emit(
      state.copyWith(
        isMutatingSubmission: true,
        clearSubmissionActionError: true,
      ),
    );

    final result = await usecase(
      participantId: event.participantId,
      submissionId: event.submissionId,
      attachments: event.attachments,
      notes: event.notes,
      receiverNik: event.receiverNik,
      receiverName: event.receiverName,
    );

    if (result.isLeft) {
      final msg = result.left.message;
      AppLogger.e('[ACTIVATION_BLOC] Update submission failed: $msg');
      emit(
        state.copyWith(
          isMutatingSubmission: false,
          submissionActionError: msg,
        ),
      );
      event.onError?.call(msg);
      return;
    }

    final updated = result.right;
    final pid = event.participantId.toString();
    final reloadResult = await getActivationSubmissionsUsecase(
      participantId: pid,
    );

    reloadResult.fold(
      (failure) {
        AppLogger.w(
          '[ACTIVATION_BLOC] Reload submissions after update failed: ${failure.message}',
        );
        final currentList = state.submissionsForParticipant(pid);
        final replaced = currentList
            .map((item) => item.id == updated.id ? updated : item)
            .toList();
        emit(
          _applySubmissionsForParticipant(
            participantId: pid,
            submissions: replaced,
            isMutatingSubmission: false,
            targetDone: updated.targetDone,
            totalTarget: updated.totalTarget,
          ),
        );
      },
      (submissions) {
        emit(
          _applySubmissionsForParticipant(
            participantId: pid,
            submissions: submissions,
            isMutatingSubmission: false,
            targetDone: updated.targetDone,
            totalTarget: updated.totalTarget,
          ),
        );
      },
    );

    event.onSuccess?.call();
  }

  Future<void> _onDeleteSubmission(
    DeleteActivationSubmissionApiEvent event,
    Emitter<ActivationState> emit,
  ) async {
    if (state.isMutatingSubmission) return;
    final usecase = deleteActivationReportUsecase;
    if (usecase == null) {
      const msg = 'Layanan hapus laporan belum tersedia';
      emit(state.copyWith(submissionActionError: msg));
      event.onError?.call(msg);
      return;
    }

    emit(
      state.copyWith(
        isMutatingSubmission: true,
        clearSubmissionActionError: true,
      ),
    );

    final result = await usecase(
      participantId: event.participantId,
      submissionId: event.submissionId,
    );

    if (result.isLeft) {
      final msg = result.left.message;
      AppLogger.e('[ACTIVATION_BLOC] Delete submission failed: $msg');
      emit(
        state.copyWith(
          isMutatingSubmission: false,
          submissionActionError: msg,
        ),
      );
      event.onError?.call(msg);
      return;
    }

    final pid = event.participantId.toString();
    final reloadResult = await getActivationSubmissionsUsecase(
      participantId: pid,
    );

    reloadResult.fold(
      (failure) {
        AppLogger.w(
          '[ACTIVATION_BLOC] Reload submissions after delete failed: ${failure.message}',
        );
        final remaining = state
            .submissionsForParticipant(pid)
            .where((item) => item.id != event.submissionId)
            .toList();
        emit(
          _applySubmissionsForParticipant(
            participantId: pid,
            submissions: remaining,
            isMutatingSubmission: false,
            clampCompletedStepsToList: true,
          ),
        );
      },
      (submissions) {
        emit(
          _applySubmissionsForParticipant(
            participantId: pid,
            submissions: submissions,
            isMutatingSubmission: false,
            clampCompletedStepsToList: true,
          ),
        );
      },
    );

    event.onSuccess?.call();
  }

  ActivationReport _toReport(ActivationSubmissionEntity submission) {
    final photos = <String>[];
    final videos = <String>[];
    for (final attachment in submission.attachments) {
      if (_isVideoAttachment(attachment.mimeType)) {
        final fileUrl = attachment.fileUrl ?? '';
        if (fileUrl.isNotEmpty) videos.add(fileUrl);
        continue;
      }
      final url = attachment.fileUrl ?? attachment.filePath ?? '';
      if (url.isNotEmpty) photos.add(url);
    }

    return ActivationReport(
      id: submission.id.toString(),
      photoUrls: photos,
      videoUrls: videos,
      submittedAt:
          DateTime.tryParse(submission.createdAt ?? '') ?? DateTime.now(),
      latitude: 0.0,
      longitude: 0.0,
      notes: submission.notes,
      recipientName: submission.receiverName,
      recipientNik: submission.receiverNik,
    );
  }

  Future<void> _ensureMigrated() async {
    if (_legacyMigrated || offlineQueue == null) return;
    _legacyMigrated = true;
    try {
      await pendingReportStore.migrateToSharedQueue(offlineQueue!);
    } catch (e) {
      AppLogger.w('[ACTIVATION_BLOC] Legacy migration warning: $e');
    }
  }

  PendingActivationReportModel _toPendingModel(OfflineQueueItem item) {
    return PendingActivationReportModel(
      id: item.id,
      userId: item.userId,
      participantId: item.payload['participant_id'] as String? ?? '',
      activityTitle: item.payload['activity_title'] as String? ?? 'Penugasan',
      attachmentPaths: item.attachments.map((a) => a.localPath).toList(),
      createdAt: item.createdAt,
      notes: item.payload['notes'] as String?,
      receiverNik: item.payload['receiver_nik'] as String?,
      receiverName: item.payload['receiver_name'] as String?,
      lastError: item.lastError ?? item.payload['last_error'] as String?,
    );
  }

  Future<bool> _enqueueReport(
    SubmitActivationReportApiEvent event,
    Emitter<ActivationState> emit,
  ) async {
    try {
      final userId = await _currentUserId();
      if (userId == null) return false;

      if (offlineQueue != null) {
        await _ensureMigrated();
        final queuedItem = await offlineQueue!.enqueue(
          userId: userId,
          featureType: OfflineFeatureType.activation,
          payload: <String, dynamic>{
            'participant_id': event.participantId,
            'activity_title': event.activityTitle,
            if (event.notes != null) 'notes': event.notes,
            if (event.receiverNik != null) 'receiver_nik': event.receiverNik,
            if (event.receiverName != null) 'receiver_name': event.receiverName,
          },
          attachments: event.attachments,
          attachmentFieldKey: 'files[]',
        );
        emit(
          state.copyWith(
            pendingReports: [
              ...state.pendingReports,
              _toPendingModel(queuedItem),
            ],
          ),
        );
        return true;
      }

      final queued = await pendingReportStore.enqueue(
        userId: userId,
        participantId: event.participantId,
        activityTitle: event.activityTitle,
        attachments: event.attachments,
        notes: event.notes,
        receiverNik: event.receiverNik,
        receiverName: event.receiverName,
      );
      emit(state.copyWith(pendingReports: [...state.pendingReports, queued]));
      return true;
    } catch (e, s) {
      AppLogger.e(
        '[ACTIVATION_BLOC] Gagal menyimpan antrean laporan: $e',
        e,
        s,
      );
      return false;
    }
  }

  Future<String?> _currentUserId() async =>
      (await authLocalDatasource.getUser())?.id.toString();

  Future<List<PendingActivationReportModel>> _visiblePendingReports() async {
    final userId = await _currentUserId();
    if (offlineQueue != null) {
      await _ensureMigrated();
      if (userId == null) return [];
      final items = await offlineQueue!.getPending(userId);
      return items
          .where((item) => item.featureType == OfflineFeatureType.activation)
          .map(_toPendingModel)
          .toList();
    }

    final reports = await pendingReportStore.getPending();
    return reports.where((report) => report.belongsTo(userId)).toList();
  }

  Future<void> _onSyncPendingReports(
    SyncPendingReportsEvent event,
    Emitter<ActivationState> emit,
  ) async {
    if (state.isSyncingPending) return;

    final visible = await _visiblePendingReports();
    final pending = event.reportId == null
        ? visible
        : visible.where((report) => report.id == event.reportId).toList();
    if (pending.isEmpty) {
      emit(state.copyWith(pendingReports: visible));
      return;
    }

    emit(state.copyWith(pendingReports: visible, isSyncingPending: true));

    final sharedItemsById = <String, OfflineQueueItem>{};
    if (offlineQueue != null) {
      final userId = await _currentUserId();
      if (userId != null) {
        final items = await offlineQueue!.getPending(userId);
        for (final item in items) {
          sharedItemsById[item.id] = item;
        }
      }
    }

    var uploaded = 0;
    final uploadedParticipants = <String>{};
    for (final report in pending) {
      final sharedItem = sharedItemsById[report.id];
      final result = await submitActivationReportUsecase(
        participantId: report.participantId,
        attachments: report.attachmentPaths.map(File.new).toList(),
        notes: report.notes,
        receiverNik: report.receiverNik,
        receiverName: report.receiverName,
        idempotencyKey: sharedItem?.clientRequestId,
      );

      if (result.isRight) {
        if (offlineQueue != null) {
          await offlineQueue!.remove(report.id);
        } else {
          await pendingReportStore.remove(report.id);
        }
        uploaded++;
        uploadedParticipants.add(report.participantId);
      } else {
        if (offlineQueue != null && sharedItem != null) {
          await offlineQueue!.updateItem(
            sharedItem.copyWith(lastError: result.left.message),
          );
        } else {
          await pendingReportStore.markError(report.id, result.left.message);
        }
      }
    }

    emit(
      state.copyWith(
        pendingReports: await _visiblePendingReports(),
        isSyncingPending: false,
      ),
    );

    if (uploaded > 0) {
      add(const LoadActivationActivitiesEvent());
      for (final participantId in uploadedParticipants) {
        add(LoadActivationSubmissionsEvent(participantId: participantId));
      }
    }
  }

  Future<void> _onDeletePendingReport(
    DeletePendingReportEvent event,
    Emitter<ActivationState> emit,
  ) async {
    if (offlineQueue != null) {
      await offlineQueue!.remove(event.id);
    } else {
      await pendingReportStore.remove(event.id);
    }
    emit(
      state.copyWith(
        pendingReports: state.pendingReports
            .where((report) => report.id != event.id)
            .toList(),
      ),
    );
  }

  bool _isVideoAttachment(String? mimeType) =>
      (mimeType ?? '').toLowerCase().startsWith('video');

  void _onSetSearchQuery(
    SetActivationSearchQueryEvent event,
    Emitter<ActivationState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onSetCategoryFilter(
    SetActivationCategoryFilterEvent event,
    Emitter<ActivationState> emit,
  ) {
    emit(
      state.copyWith(
        selectedCategoryFilter: event.category,
        clearCategory: event.category == null,
      ),
    );
  }

  void _onSetStatusFilter(
    SetActivationStatusFilterEvent event,
    Emitter<ActivationState> emit,
  ) {
    emit(
      state.copyWith(
        selectedStatusFilter: event.status,
        clearStatus: event.status == null,
      ),
    );
  }

  void _onSetSortOption(
    SetActivationSortOptionEvent event,
    Emitter<ActivationState> emit,
  ) {
    emit(state.copyWith(selectedSortOption: event.sortOption));
  }

  void _onClearSearch(
    ClearActivationSearchEvent event,
    Emitter<ActivationState> emit,
  ) {
    emit(state.copyWith(searchQuery: ''));
  }

  void _onResetFilters(
    ResetActivationFiltersEvent event,
    Emitter<ActivationState> emit,
  ) {
    emit(
      state.copyWith(
        searchQuery: '',
        clearCategory: true,
        clearStatus: true,
        selectedSortOption: ActivationSortOption.deadlineTerdekat,
      ),
    );
  }

  void _onAddReport(
    AddActivationReportEvent event,
    Emitter<ActivationState> emit,
  ) {
    final activities = List<ActivationActivity>.from(state.activities);
    final index = activities.indexWhere((act) => act.id == event.activityId);
    if (index != -1) {
      final old = activities[index];
      final updatedReports = List<ActivationReport>.from(old.reports)
        ..add(event.report);
      final newCompleted = (old.completedSteps + 1).clamp(0, old.totalSteps);
      final newStatus = (newCompleted >= old.totalSteps)
          ? ActivationStatus.selesai
          : (old.status == ActivationStatus.terjadwal
                ? ActivationStatus.sedangBerjalan
                : old.status);

      activities[index] = old.copyWith(
        reports: updatedReports,
        completedSteps: newCompleted,
        status: newStatus,
      );

      emit(state.copyWith(activities: activities));
    }
  }

  static EventTransformer<E> _droppable<E>() {
    return (events, mapper) {
      late final StreamController<E> controller;
      StreamSubscription<E>? activeSubscription;
      StreamSubscription<E>? sourceSubscription;
      var isSourceDone = false;

      controller = StreamController<E>(
        sync: true,
        onListen: () {
          sourceSubscription = events.listen(
            (event) {
              if (activeSubscription != null) return;
              var isDone = false;
              activeSubscription = mapper(event).listen(
                controller.add,
                onError: controller.addError,
                onDone: () {
                  isDone = true;
                  activeSubscription = null;
                  if (isSourceDone && !controller.isClosed) {
                    controller.close();
                  }
                },
              );
              if (isDone) {
                activeSubscription = null;
              }
            },
            onError: controller.addError,
            onDone: () {
              isSourceDone = true;
              if (activeSubscription == null && !controller.isClosed) {
                controller.close();
              }
            },
          );
        },
        onCancel: () async {
          await activeSubscription?.cancel();
          activeSubscription = null;
          await sourceSubscription?.cancel();
          sourceSubscription = null;
        },
      );

      return controller.stream;
    };
  }
}
