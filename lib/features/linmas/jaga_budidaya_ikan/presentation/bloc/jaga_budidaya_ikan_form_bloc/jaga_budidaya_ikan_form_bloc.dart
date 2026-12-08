import 'dart:io';

import 'package:akar/core/bloc/bloc_transformers.dart';
import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_site_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/create_budidaya_ikan_report_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/get_budidaya_ikan_sites_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/update_budidaya_ikan_report_usecase.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:akar/web_demo/services/demo_location_provider.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';

part 'jaga_budidaya_ikan_form_event.dart';
part 'jaga_budidaya_ikan_form_state.dart';

class JagaBudidayaIkanFormBloc
    extends Bloc<JagaBudidayaIkanFormEvent, JagaBudidayaIkanFormState> {
  final GetBudidayaIkanSitesUseCase _getSites;
  final CreateBudidayaIkanReportUseCase _createReport;
  final UpdateBudidayaIkanReportUseCase _updateReport;
  final OfflineQueueLocalDatasource? _offlineQueue;
  final AuthLocalDatasource? _authLocalDatasource;
  final Future<Position?> Function() _positionFetcher;

  JagaBudidayaIkanFormBloc({
    required GetBudidayaIkanSitesUseCase getSites,
    required CreateBudidayaIkanReportUseCase createReport,
    required UpdateBudidayaIkanReportUseCase updateReport,
    OfflineQueueLocalDatasource? offlineQueue,
    AuthLocalDatasource? authLocalDatasource,
    Future<Position?> Function()? positionFetcher,
  }) : _getSites = getSites,
       _createReport = createReport,
       _updateReport = updateReport,
       _offlineQueue = offlineQueue,
       _authLocalDatasource = authLocalDatasource,
       _positionFetcher = positionFetcher ?? _defaultPositionFetcher,
       super(const JagaBudidayaIkanFormState()) {
    on<LoadBudidayaIkanSitesEvent>(_onLoadSites);
    on<SubmitBudidayaIkanReportEvent>(
      _onSubmit,
      transformer: droppableTransformer(),
    );
    on<ClearBudidayaIkanFormFeedbackEvent>(_onClearFeedback);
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

  Future<void> _onLoadSites(
    LoadBudidayaIkanSitesEvent event,
    Emitter<JagaBudidayaIkanFormState> emit,
  ) async {
    emit(state.copyWith(isLoadingSites: true));

    Position? position;
    if (event.fetchGps) {
      position = await _positionFetcher();
    }

    final result = await _getSites(
      lat: position?.latitude,
      lng: position?.longitude,
    );

    result.fold(
      (failure) {
        AppLogger.w(
          '[JAGA_BUDIDAYA_IKAN_FORM_BLOC] Failed to load sites: ${failure.message}',
        );
        emit(state.copyWith(isLoadingSites: false));
      },
      (sites) {
        final sorted = _attachAndSortDistances(
          sites,
          lat: position?.latitude,
          lng: position?.longitude,
        );
        emit(
          state.copyWith(
            sites: sorted,
            isLoadingSites: false,
            userLatitude: position?.latitude,
            userLongitude: position?.longitude,
          ),
        );
      },
    );
  }

  List<BudidayaIkanSiteEntity> _attachAndSortDistances(
    List<BudidayaIkanSiteEntity> items, {
    double? lat,
    double? lng,
  }) {
    if (lat == null || lng == null) return items;
    final enriched = items.map((site) {
      if (site.latitude == null || site.longitude == null) return site;
      final dist = Geolocator.distanceBetween(
        lat,
        lng,
        site.latitude!,
        site.longitude!,
      );
      return site.copyWith(distanceMeters: dist);
    }).toList();

    enriched.sort((a, b) {
      final da = a.distanceMeters ?? double.infinity;
      final db = b.distanceMeters ?? double.infinity;
      return da.compareTo(db);
    });
    return enriched;
  }

  Future<void> _onSubmit(
    SubmitBudidayaIkanReportEvent event,
    Emitter<JagaBudidayaIkanFormState> emit,
  ) async {
    emit(
      state.copyWith(
        submitStatus: JagaBudidayaIkanFormSubmitStatus.submitting,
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
              submitStatus: JagaBudidayaIkanFormSubmitStatus.failure,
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
                submitStatus: JagaBudidayaIkanFormSubmitStatus.queuedOffline,
                message:
                    'Koneksi terputus. Laporan disimpan ke antrean offline dan akan dikirim otomatis saat daring.',
              ),
            );
            return;
          }
        }

        emit(
          state.copyWith(
            submitStatus: JagaBudidayaIkanFormSubmitStatus.failure,
            message: failure.message,
          ),
        );
      },
      (saved) async {
        emit(
          state.copyWith(
            submitStatus: JagaBudidayaIkanFormSubmitStatus.success,
            savedReport: saved,
            message: isEdit
                ? 'Perubahan laporan Jaga Budidaya Ikan berhasil disimpan.'
                : 'Laporan Jaga Budidaya Ikan berhasil dikirim.',
          ),
        );
      },
    );
  }

  Future<bool> _enqueueOfflineReport(
    BudidayaIkanReportSubmissionParams params,
  ) async {
    try {
      final cachedId = _authLocalDatasource?.getCachedUserId();
      final userId = (cachedId != null && cachedId.isNotEmpty)
          ? cachedId
          : ((await _authLocalDatasource?.getUser())?.id.toString() ??
                'unknown');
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
        featureType: OfflineFeatureType.jagaBudidayaIkan,
        userId: userId,
        payload: {
          if (params.siteId != null) 'site_id': params.siteId,
          'site_name': params.siteName,
          if (params.customSiteName != null)
            'custom_site_name': params.customSiteName,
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
          'fish_type': params.fishType.apiValue,
          'cultivation_stage': params.cultivationStage.apiValue,
          'condition_status': params.conditionStatus.apiValue,
          if (params.conditionStatus != BudidayaIkanConditionStatus.normal &&
              params.urgencyLevel != null)
            'urgency_level': params.urgencyLevel!.apiValue,
          'issue_tags':
              params.conditionStatus == BudidayaIkanConditionStatus.normal
              ? const <String>[]
              : params.issueTags.map((e) => e.apiValue).toList(),
          'title': params.title,
          'description': params.description,
        },
        attachments: files,
        attachmentFieldKey: 'attachments[]',
      );
      return true;
    } catch (e, s) {
      AppLogger.e(
        '[JAGA_BUDIDAYA_IKAN_FORM_BLOC] Failed to enqueue offline report',
        e,
        s,
      );
      return false;
    }
  }

  void _onClearFeedback(
    ClearBudidayaIkanFormFeedbackEvent event,
    Emitter<JagaBudidayaIkanFormState> emit,
  ) {
    emit(
      state.copyWith(
        submitStatus: JagaBudidayaIkanFormSubmitStatus.idle,
        clearFeedback: true,
      ),
    );
  }
}
