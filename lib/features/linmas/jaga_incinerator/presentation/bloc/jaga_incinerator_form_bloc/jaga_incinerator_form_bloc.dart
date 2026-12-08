import 'dart:io';

import 'package:akar/core/bloc/bloc_transformers.dart';
import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_unit_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/create_incinerator_report_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/get_incinerator_units_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/update_incinerator_report_usecase.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:akar/web_demo/services/demo_location_provider.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';

part 'jaga_incinerator_form_event.dart';
part 'jaga_incinerator_form_state.dart';

class JagaIncineratorFormBloc
    extends Bloc<JagaIncineratorFormEvent, JagaIncineratorFormState> {
  final GetIncineratorUnitsUseCase _getUnits;
  final CreateIncineratorReportUseCase _createReport;
  final UpdateIncineratorReportUseCase _updateReport;
  final OfflineQueueLocalDatasource? _offlineQueue;
  final AuthLocalDatasource? _authLocalDatasource;
  final Future<Position?> Function() _positionFetcher;

  JagaIncineratorFormBloc({
    required this._getUnits,
    required this._createReport,
    required this._updateReport,
    this._offlineQueue,
    this._authLocalDatasource,
    Future<Position?> Function()? positionFetcher,
  }) : _positionFetcher = positionFetcher ?? _defaultPositionFetcher,
       super(const JagaIncineratorFormState()) {
    on<LoadIncineratorUnitsEvent>(_onLoadUnits);
    on<SubmitIncineratorReportEvent>(
      _onSubmit,
      transformer: droppableTransformer(),
    );
    on<ClearIncineratorFormFeedbackEvent>(_onClearFeedback);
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

  Future<void> _onLoadUnits(
    LoadIncineratorUnitsEvent event,
    Emitter<JagaIncineratorFormState> emit,
  ) async {
    emit(state.copyWith(isLoadingUnits: true));

    Position? position;
    if (event.fetchGps) {
      position = await _positionFetcher();
    }

    final result = await _getUnits(
      lat: position?.latitude,
      lng: position?.longitude,
    );

    result.fold(
      (failure) {
        AppLogger.w(
          '[JAGA_INCINERATOR_FORM_BLOC] Failed to load units: ${failure.message}',
        );
        emit(state.copyWith(isLoadingUnits: false));
      },
      (units) {
        final sorted = _attachAndSortDistances(
          units,
          lat: position?.latitude,
          lng: position?.longitude,
        );
        emit(
          state.copyWith(
            units: sorted,
            isLoadingUnits: false,
            userLatitude: position?.latitude,
            userLongitude: position?.longitude,
          ),
        );
      },
    );
  }

  List<IncineratorUnitEntity> _attachAndSortDistances(
    List<IncineratorUnitEntity> items, {
    double? lat,
    double? lng,
  }) {
    if (lat == null || lng == null) return items;
    final enriched = items.map((unit) {
      if (unit.latitude == null || unit.longitude == null) return unit;
      final dist = Geolocator.distanceBetween(
        lat,
        lng,
        unit.latitude!,
        unit.longitude!,
      );
      return unit.copyWith(distanceMeters: dist);
    }).toList();

    enriched.sort((a, b) {
      final da = a.distanceMeters ?? double.infinity;
      final db = b.distanceMeters ?? double.infinity;
      return da.compareTo(db);
    });
    return enriched;
  }

  Future<void> _onSubmit(
    SubmitIncineratorReportEvent event,
    Emitter<JagaIncineratorFormState> emit,
  ) async {
    emit(
      state.copyWith(
        submitStatus: JagaIncineratorFormSubmitStatus.submitting,
        clearFeedback: true,
      ),
    );

    final isEdit = event.editReportId != null;
    final result = isEdit
        ? await _updateReport(id: event.editReportId!, params: event.params)
        : await _createReport(event.params);

    await result.fold(
      (failure) async {
        if (failure is ValidationFailure) {
          emit(
            state.copyWith(
              submitStatus: JagaIncineratorFormSubmitStatus.failure,
              message: failure.message,
              fieldErrors: failure.fieldErrors,
            ),
          );
          return;
        }

        if (!isEdit && _offlineQueue != null && failure.isRetryable) {
          final queued = await _enqueueOfflineReport(event.params);
          if (queued) {
            emit(
              state.copyWith(
                submitStatus: JagaIncineratorFormSubmitStatus.queuedOffline,
                message:
                    'Koneksi terputus. Laporan disimpan ke antrean offline dan akan dikirim otomatis saat daring.',
              ),
            );
            return;
          }
        }

        emit(
          state.copyWith(
            submitStatus: JagaIncineratorFormSubmitStatus.failure,
            message: failure.message,
          ),
        );
      },
      (saved) async {
        emit(
          state.copyWith(
            submitStatus: JagaIncineratorFormSubmitStatus.success,
            savedReport: saved,
            message: isEdit
                ? 'Perubahan laporan Jaga Incinerator berhasil disimpan.'
                : 'Laporan Jaga Incinerator berhasil dikirim.',
          ),
        );
      },
    );
  }

  Future<bool> _enqueueOfflineReport(
    IncineratorReportSubmissionParams params,
  ) async {
    try {
      final user = await _authLocalDatasource?.getUser();
      final userId = user?.id.toString() ?? 'unknown';
      final files = params.attachmentPaths
          .map((p) => p.trim())
          .where(
            (p) =>
                p.isNotEmpty &&
                !p.startsWith('http://') &&
                !p.startsWith('https://'),
          )
          .map(File.new)
          .toList();

      await _offlineQueue!.enqueue(
        featureType: OfflineFeatureType.jagaIncinerator,
        userId: userId,
        payload: {
          if (params.unitId != null) 'unit_id': params.unitId,
          'unit_name': params.unitName,
          if (params.customUnitName != null)
            'custom_unit_name': params.customUnitName,
          if (params.provinceId != null) 'province_id': params.provinceId,
          if (params.provinceName != null) 'province_name': params.provinceName,
          if (params.regencyId != null) 'regency_id': params.regencyId,
          if (params.regencyName != null) 'regency_name': params.regencyName,
          if (params.districtId != null) 'district_id': params.districtId,
          if (params.districtName != null) 'district_name': params.districtName,
          if (params.villageId != null) 'village_id': params.villageId,
          if (params.villageName != null) 'village_name': params.villageName,
          'address': params.address,
          'latitude': params.latitude,
          'longitude': params.longitude,
          'condition_status': params.conditionStatus.apiValue,
          if (params.urgencyLevel != null)
            'urgency_level': params.urgencyLevel!.apiValue,
          'issue_tags': params.issueTags.map((e) => e.apiValue).toList(),
          'title': params.title,
          'description': params.description,
        },
        attachments: files,
        attachmentFieldKey: 'attachments[]',
      );
      return true;
    } catch (e, s) {
      AppLogger.e(
        '[JAGA_INCINERATOR_FORM_BLOC] Failed to enqueue offline report',
        e,
        s,
      );
      return false;
    }
  }

  void _onClearFeedback(
    ClearIncineratorFormFeedbackEvent event,
    Emitter<JagaIncineratorFormState> emit,
  ) {
    emit(
      state.copyWith(
        submitStatus: JagaIncineratorFormSubmitStatus.idle,
        clearFeedback: true,
      ),
    );
  }
}
