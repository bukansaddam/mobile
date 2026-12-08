import 'dart:io';

import 'package:akar/core/bloc/bloc_transformers.dart';
import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/web_demo/services/demo_location_provider.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_location_entity.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/create_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/delete_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/get_mijel_deposits_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/get_mijel_locations_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/update_mijel_deposit_usecase.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

part 'mijel_event.dart';
part 'mijel_state.dart';

class MijelBloc extends Bloc<MijelEvent, MijelState> {
  static const int _defaultPerPage = 10;

  final GetMijelDepositsUseCase _getDeposits;
  final GetMijelLocationsUseCase _getLocations;
  final CreateMijelDepositUseCase _createDeposit;
  final UpdateMijelDepositUseCase _updateDeposit;
  final DeleteMijelDepositUseCase _deleteDeposit;
  final OfflineQueueLocalDatasource? _offlineQueue;
  final AuthLocalDatasource? _authLocalDatasource;
  final Future<Position?> Function() _positionFetcher;

  MijelBloc({
    required GetMijelDepositsUseCase getDepositsUseCase,
    required GetMijelLocationsUseCase getLocationsUseCase,
    required CreateMijelDepositUseCase createDepositUseCase,
    required UpdateMijelDepositUseCase updateDepositUseCase,
    required DeleteMijelDepositUseCase deleteDepositUseCase,
    this._offlineQueue,
    this._authLocalDatasource,
    Future<Position?> Function()? positionFetcher,
  }) : _getDeposits = getDepositsUseCase,
       _getLocations = getLocationsUseCase,
       _createDeposit = createDepositUseCase,
       _updateDeposit = updateDepositUseCase,
       _deleteDeposit = deleteDepositUseCase,
       _positionFetcher = positionFetcher ?? _defaultPositionFetcher,
       super(const MijelState()) {
    on<FetchMijelDepositsEvent>(_onFetchDeposits);
    on<LoadMoreMijelDepositsEvent>(
      _onLoadMoreDeposits,
      transformer: droppableTransformer(),
    );
    on<ApplyMijelFilterEvent>(_onApplyFilter);
    on<ResetMijelFilterEvent>(_onResetFilter);
    on<FetchMijelLocationsEvent>(_onFetchLocations);
    on<CreateMijelDepositEvent>(
      _onCreateDeposit,
      transformer: droppableTransformer(),
    );
    on<UpdateMijelDepositEvent>(
      _onUpdateDeposit,
      transformer: droppableTransformer(),
    );
    on<DeleteMijelDepositEvent>(
      _onDeleteDeposit,
      transformer: droppableTransformer(),
    );
    on<FetchMijelAnalisisEvent>(_onFetchAnalisis);
    on<ClearMijelActionFeedbackEvent>(_onClearActionFeedback);
    on<ResetMijelSessionEvent>(_onResetSession);
  }

  static Future<Position?> _defaultPositionFetcher() async {
    if (WebDemoConfig.isEnabled) {
      return DemoLocationProvider.defaultPosition;
    }
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 6),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _onFetchDeposits(
    FetchMijelDepositsEvent event,
    Emitter<MijelState> emit,
  ) async {
    final hasExisting = state.deposits.isNotEmpty;
    if (event.isRefresh && hasExisting) {
      emit(state.copyWith(isRefreshing: true, clearErrorMessage: true));
    } else {
      emit(
        state.copyWith(
          listStatus: MijelListStatus.loading,
          clearErrorMessage: true,
          clearLoadMoreError: true,
        ),
      );
    }

    final result = await _getDeposits(
      page: 1,
      perPage: _defaultPerPage,
      sortBy: state.sortBy,
      sortDirection: state.sortDirection,
      locationId: state.selectedLocationId,
    );

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            listStatus: hasExisting && event.isRefresh
                ? MijelListStatus.loaded
                : MijelListStatus.failure,
            isRefreshing: false,
            errorMessage: failure.message,
          ),
        );
      },
      (pageData) {
        emit(
          state.copyWith(
            listStatus: MijelListStatus.loaded,
            deposits: pageData.items,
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

  Future<void> _onLoadMoreDeposits(
    LoadMoreMijelDepositsEvent event,
    Emitter<MijelState> emit,
  ) async {
    if (state.isLoadingMore || state.isRefreshing || !state.hasNextPage) return;

    emit(state.copyWith(isLoadingMore: true, clearLoadMoreError: true));
    final nextPage = state.currentPage + 1;

    final result = await _getDeposits(
      page: nextPage,
      perPage: _defaultPerPage,
      sortBy: state.sortBy,
      sortDirection: state.sortDirection,
      locationId: state.selectedLocationId,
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
            deposits: [...state.deposits, ...pageData.items],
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

  Future<void> _onApplyFilter(
    ApplyMijelFilterEvent event,
    Emitter<MijelState> emit,
  ) async {
    emit(
      state.copyWith(
        sortBy: event.sortBy ?? state.sortBy,
        sortDirection: event.sortDirection ?? state.sortDirection,
        selectedLocationId: event.clearLocation
            ? null
            : (event.locationId ?? state.selectedLocationId),
        selectedLocationName: event.clearLocation
            ? null
            : (event.locationName ?? state.selectedLocationName),
        clearSelectedLocation: event.clearLocation,
      ),
    );
    await _onFetchDeposits(const FetchMijelDepositsEvent(), emit);
  }

  Future<void> _onResetFilter(
    ResetMijelFilterEvent event,
    Emitter<MijelState> emit,
  ) async {
    emit(
      state.copyWith(
        sortBy: MijelSortBy.date,
        sortDirection: MijelSortDirection.desc,
        clearSelectedLocation: true,
      ),
    );
    await _onFetchDeposits(const FetchMijelDepositsEvent(), emit);
  }

  Future<void> _onFetchLocations(
    FetchMijelLocationsEvent event,
    Emitter<MijelState> emit,
  ) async {
    emit(state.copyWith(isLoadingLocations: true));

    Position? position;
    if (event.fetchGps) {
      position = await _positionFetcher();
    }

    final result = await _getLocations(
      lat: position?.latitude,
      lng: position?.longitude,
    );

    result.fold(
      (failure) {
        AppLogger.w('[MIJEL_BLOC] Failed to load locations: ${failure.message}');
        emit(state.copyWith(isLoadingLocations: false));
      },
      (res) {
        final sorted = _attachAndSortDistances(
          res.locations,
          lat: position?.latitude,
          lng: position?.longitude,
        );
        emit(
          state.copyWith(
            locations: sorted,
            defaultPricePerLiter: res.defaultPricePerLiter,
            userLatitude: position?.latitude,
            userLongitude: position?.longitude,
            isLoadingLocations: false,
          ),
        );
      },
    );
  }

  List<MijelLocationEntity> _attachAndSortDistances(
    List<MijelLocationEntity> items, {
    double? lat,
    double? lng,
  }) {
    if (lat == null || lng == null) return items;
    final enriched = items.map((loc) {
      if (loc.latitude == null || loc.longitude == null) return loc;
      final dist = Geolocator.distanceBetween(
        lat,
        lng,
        loc.latitude!,
        loc.longitude!,
      );
      return loc.copyWith(distanceMeters: dist);
    }).toList();

    enriched.sort((a, b) {
      final da = a.distanceMeters ?? double.infinity;
      final db = b.distanceMeters ?? double.infinity;
      return da.compareTo(db);
    });
    return enriched;
  }

  Future<void> _onCreateDeposit(
    CreateMijelDepositEvent event,
    Emitter<MijelState> emit,
  ) async {
    emit(
      state.copyWith(
        actionStatus: MijelActionStatus.submitting,
        clearActionFeedback: true,
      ),
    );

    final result = await _createDeposit(
      locationId: event.locationId,
      volumeLiter: event.volumeLiter,
      reportDate: event.reportDate,
      notes: event.notes,
      photoPath: event.photoPath,
    );

    await result.fold(
      (failure) async {
        if (failure is ValidationFailure) {
          emit(
            state.copyWith(
              actionStatus: MijelActionStatus.failure,
              actionMessage: failure.message,
              fieldErrors: failure.fieldErrors,
            ),
          );
          return;
        }

        if (_offlineQueue != null && failure.isRetryable) {
          final queued = await _enqueueOfflineDeposit(event);
          if (queued) {
            emit(
              state.copyWith(
                actionStatus: MijelActionStatus.queuedOffline,
                actionMessage:
                    'Koneksi terputus. Setoran disimpan ke antrean offline dan akan dikirim otomatis saat daring.',
              ),
            );
            return;
          }
        }

        emit(
          state.copyWith(
            actionStatus: MijelActionStatus.failure,
            actionMessage: failure.message,
          ),
        );
      },
      (created) async {
        emit(
          state.copyWith(
            actionStatus: MijelActionStatus.success,
            actionMessage: 'Setoran mijel berhasil dicatat.',
          ),
        );
        await _onFetchDeposits(const FetchMijelDepositsEvent(isRefresh: true), emit);
      },
    );
  }

  Future<bool> _enqueueOfflineDeposit(CreateMijelDepositEvent event) async {
    try {
      final user = await _authLocalDatasource?.getUser();
      final userId = user?.id.toString() ?? 'unknown';
      final attachments = <File>[];
      final photoPath = event.photoPath?.trim();
      if (photoPath != null && photoPath.isNotEmpty) {
        attachments.add(File(photoPath));
      }
      await _offlineQueue!.enqueue(
        featureType: OfflineFeatureType.mijel,
        userId: userId,
        payload: {
          'location_id': event.locationId,
          'location_name': event.locationName,
          'volume_liter': event.volumeLiter,
          'report_date': event.reportDate,
          if (event.notes != null && event.notes!.trim().isNotEmpty)
            'notes': event.notes!.trim(),
        },
        attachments: attachments,
        attachmentFieldKey: 'photo',
      );
      return true;
    } catch (e, s) {
      AppLogger.e('[MIJEL_BLOC] Failed to enqueue offline deposit', e, s);
      return false;
    }
  }

  Future<void> _onUpdateDeposit(
    UpdateMijelDepositEvent event,
    Emitter<MijelState> emit,
  ) async {
    emit(
      state.copyWith(
        actionStatus: MijelActionStatus.submitting,
        clearActionFeedback: true,
      ),
    );

    final result = await _updateDeposit(
      id: event.id,
      locationId: event.locationId,
      volumeLiter: event.volumeLiter,
      reportDate: event.reportDate,
      notes: event.notes,
      photoPath: event.photoPath,
      removePhoto: event.removePhoto,
    );

    await result.fold(
      (failure) async {
        final isConflict = failure.statusCode == 409;
        emit(
          state.copyWith(
            actionStatus: MijelActionStatus.failure,
            actionMessage: failure.message,
            fieldErrors: failure is ValidationFailure
                ? failure.fieldErrors
                : const {},
            lastConflictDetected: isConflict,
          ),
        );
        if (isConflict) {
          await _onFetchDeposits(
            const FetchMijelDepositsEvent(isRefresh: true),
            emit,
          );
        }
      },
      (updated) async {
        emit(
          state.copyWith(
            actionStatus: MijelActionStatus.success,
            actionMessage: 'Perubahan setoran mijel berhasil disimpan.',
          ),
        );
        await _onFetchDeposits(
          const FetchMijelDepositsEvent(isRefresh: true),
          emit,
        );
      },
    );
  }

  Future<void> _onDeleteDeposit(
    DeleteMijelDepositEvent event,
    Emitter<MijelState> emit,
  ) async {
    emit(
      state.copyWith(
        actionStatus: MijelActionStatus.submitting,
        clearActionFeedback: true,
      ),
    );

    final result = await _deleteDeposit(event.id);
    await result.fold(
      (failure) async {
        final isConflict = failure.statusCode == 409;
        emit(
          state.copyWith(
            actionStatus: MijelActionStatus.failure,
            actionMessage: failure.message,
            lastConflictDetected: isConflict,
          ),
        );
        if (isConflict) {
          await _onFetchDeposits(
            const FetchMijelDepositsEvent(isRefresh: true),
            emit,
          );
        }
      },
      (_) async {
        emit(
          state.copyWith(
            actionStatus: MijelActionStatus.success,
            actionMessage: 'Setoran mijel berhasil dihapus.',
          ),
        );
        await _onFetchDeposits(
          const FetchMijelDepositsEvent(isRefresh: true),
          emit,
        );
      },
    );
  }

  Future<void> _onFetchAnalisis(
    FetchMijelAnalisisEvent event,
    Emitter<MijelState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoadingAnalisis: true,
        clearAnalisisError: true,
      ),
    );

    final fmt = DateFormat('yyyy-MM-dd');
    final result = await _getDeposits(
      page: 1,
      perPage: 1,
      dateFrom: event.dateFrom != null ? fmt.format(event.dateFrom!) : null,
      dateTo: event.dateTo != null ? fmt.format(event.dateTo!) : null,
    );

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            isLoadingAnalisis: false,
            analisisErrorMessage: failure.message,
          ),
        );
      },
      (pageData) {
        emit(
          state.copyWith(
            analisisSummary: pageData.summary,
            isLoadingAnalisis: false,
            clearAnalisisError: true,
          ),
        );
      },
    );
  }

  void _onClearActionFeedback(
    ClearMijelActionFeedbackEvent event,
    Emitter<MijelState> emit,
  ) {
    emit(
      state.copyWith(
        actionStatus: MijelActionStatus.idle,
        clearActionFeedback: true,
      ),
    );
  }

  void _onResetSession(
    ResetMijelSessionEvent event,
    Emitter<MijelState> emit,
  ) {
    emit(const MijelState());
  }
}
