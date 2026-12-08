import 'dart:io';

import 'package:akar/features/auth/data/models/auth_model.dart';
import 'package:akar/features/linmas/activation/data/datasources/activation_remote_datasource.dart';
import 'package:akar/features/linmas/activation/data/models/activation_run_model.dart';
import 'package:akar/features/linmas/activation/data/models/activation_submission_model.dart';
import 'package:akar/features/linmas/dashboard/data/datasources/member_dashboard_remote_datasource.dart';
import 'package:akar/features/linmas/dashboard/data/models/member_dashboard_model.dart';
import 'package:akar/features/linmas/data_update/data/datasources/data_update_remote_datasource.dart';
import 'package:akar/features/linmas/data_update/data/models/data_update_profile_model.dart';
import 'package:akar/features/linmas/data_update/domain/entities/submit_data_update_params.dart';
import 'package:akar/features/linmas/panic/data/datasources/panic_remote_datasource.dart';
import 'package:akar/features/linmas/panic/data/models/panic_model.dart';
import 'package:akar/features/linmas/presensi/data/datasources/presensi_remote_datasource.dart';
import 'package:akar/features/linmas/presensi/data/models/presensi_model.dart';
import 'package:akar/features/linmas/ronda_malam/data/datasources/ronda_remote_datasource.dart';
import 'package:akar/features/linmas/ronda_malam/data/models/ronda_laporan_model.dart';
import 'package:akar/features/linmas/tracking/data/datasources/tracking_remote_datasource.dart';
import 'package:akar/features/linmas/tracking/data/models/tracking_response_model.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:akar/web_demo/services/demo_location_provider.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';

/// In-memory demo implementation of [MemberDashboardRemoteDataSource].
class WebDemoMemberDashboardRemoteDataSource
    implements MemberDashboardRemoteDataSource {
  WebDemoMemberDashboardRemoteDataSource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 100),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<MemberDashboardModel> getMemberDashboard() async {
    await _delay();
    final user = _store.activeUser;
    final waste = _store.bankSampahSummary;
    final firstSurvey = _store.surveys.isNotEmpty ? _store.surveys.first : null;
    final surveyId = firstSurvey?['id'] as int?;
    final isSurveyFilled =
        surveyId != null && _store.submittedSurveyIds.contains(surveyId);

    return MemberDashboardModel(
      user: MemberDashboardUserModel(
        id: user.id,
        name: user.name ?? 'Petugas Wilayah',
        username: user.username ?? 'demo-linmas-01',
        email: user.email ?? '',
        phone: user.phoneNumber,
        membershipNo: _store.activationStatus['member_code'] as String? ??
            'DEMO-WIL-04',
        nik: user.nik,
        photoUrl: user.profilePic,
        role: user.role ?? 'officer',
        status: 'online',
      ),
      waste: MemberDashboardWasteModel(
        totalEarnings: (waste['total_points'] as num? ?? 370).toDouble() * 100,
        totalWeightKg: (waste['total_weight_kg'] as num? ?? 18.5).toDouble(),
        totalDeposits: (waste['total_transactions'] as num? ?? 4).toInt(),
      ),
      survey: MemberDashboardSurveyModel(
        isAvailable: firstSurvey != null,
        isFilled: isSurveyFilled,
        period: 'Desember 2026',
        month: '12',
        year: 2026,
        surveyId: surveyId,
        surveyTitle: firstSurvey?['title'] as String? ??
            'Survei Kepuasan Layanan Lingkungan',
        description: firstSurvey?['description'] as String?,
        estimatedMinutes: 3,
        totalQuestions: 5,
      ),
    );
  }
}

/// In-memory demo implementation of [PresensiRemoteDatasource].
class WebDemoPresensiRemoteDatasource implements PresensiRemoteDatasource {
  WebDemoPresensiRemoteDatasource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 120),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<PresensiDataModel> submitPresensi(PresensiDataModel model) async {
    await _delay();
    final now = DateTime.now();
    final id = 'PRS-DEMO-${_store.presensiHistory.length + 1}';

    _store.presensiHistory.insert(0, <String, dynamic>{
      'id': id,
      'date': now.toIso8601String().split('T').first,
      'shift': now.hour >= 18 || now.hour < 6 ? 'Malam' : 'Siang',
      'check_in_at': now.toIso8601String(),
      'status': 'present',
      'address': model.address,
      'latitude': model.latitude,
      'longitude': model.longitude,
      'photo_url': WebDemoMediaRegistry.instance.samplePathFor(
        WebDemoMediaKind.general,
      ),
    });

    AppLogger.i('[WEB_DEMO_PRESENSI] Recorded presensi $id');
    return PresensiDataModel(
      id: id,
      userName: model.userName,
      address: model.address,
      kecamatan: model.kecamatan,
      kelurahan: model.kelurahan,
      rt: model.rt,
      rw: model.rw,
      latitude: model.latitude,
      longitude: model.longitude,
      timestamp: now,
      isSuccess: true,
    );
  }
}

/// In-memory demo implementation of [RondaRemoteDatasource].
class WebDemoRondaRemoteDatasource implements RondaRemoteDatasource {
  WebDemoRondaRemoteDatasource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 120),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<RondaLaporanModel> submitLaporan(
    RondaLaporanModel model, {
    String? idempotencyKey,
  }) async {
    await _delay();
    final now = DateTime.now();
    final id = 'RND-DEMO-${_store.rondaReports.length + 1}';

    _store.rondaReports.insert(0, <String, dynamic>{
      'id': id,
      'schedule_id': 1,
      'summary': model.keterangan.isNotEmpty
          ? model.keterangan
          : 'Laporan patroli lingkungan selesai dilaksanakan.',
      'photo_url': WebDemoMediaRegistry.instance.samplePathFor(
        WebDemoMediaKind.general,
      ),
      'reported_at': now.toIso8601String(),
    });

    AppLogger.i('[WEB_DEMO_RONDA] Recorded ronda report $id');
    return model.copyWith(id: id, timestamp: now);
  }
}

/// In-memory demo implementation of [TrackingRemoteDatasource].
class WebDemoTrackingRemoteDatasource implements TrackingRemoteDatasource {
  WebDemoTrackingRemoteDatasource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 80),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<TrackingResponseModel> sendLocation({
    required double latitude,
    required double longitude,
  }) async {
    await _delay();
    final user = _store.activeUser;
    final nowIso = DateTime.now().toIso8601String();

    _store.updateActiveUser(
      user.copyWith(latitude: latitude, longitude: longitude),
    );

    final entry = <String, dynamic>{
      'officer_id': user.id,
      'name': user.name ?? 'Petugas Wilayah',
      'latitude': latitude,
      'longitude': longitude,
      'updated_at': nowIso,
    };

    final idx = _store.trackingLocations.indexWhere(
      (item) => item['officer_id'] == user.id,
    );
    if (idx >= 0) {
      _store.trackingLocations[idx] = entry;
    } else {
      _store.trackingLocations.insert(0, entry);
    }

    return TrackingResponseModel(
      success: true,
      message: 'Koordinat lokasi patroli berhasil diperbarui',
    );
  }
}

/// In-memory demo implementation of [PanicRemoteDatasource].
class WebDemoPanicRemoteDatasource implements PanicRemoteDatasource {
  WebDemoPanicRemoteDatasource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 100),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<List<NearbyMemberModel>> getNearbyMembers({
    required double latitude,
    required double longitude,
  }) async {
    await _delay();
    return <NearbyMemberModel>[
      NearbyMemberModel(
        id: '201',
        name: 'Hendra Wijaya',
        role: 'Komandan Regu RW 04',
        distanceText: '180 m dari lokasi Anda',
        latitude: latitude + 0.0012,
        longitude: longitude + 0.0011,
        phone: '080000000021',
        isOnline: true,
      ),
      NearbyMemberModel(
        id: '202',
        name: 'Agus Santoso',
        role: 'Petugas Patroli RW 02',
        distanceText: '420 m dari lokasi Anda',
        latitude: latitude - 0.0018,
        longitude: longitude + 0.0016,
        phone: '080000000022',
        isOnline: true,
      ),
      NearbyMemberModel(
        id: '203',
        name: 'Ridwan Pratama',
        role: 'Petugas Pos Keamanan RW 05',
        distanceText: '750 m dari lokasi Anda',
        latitude: latitude + 0.0024,
        longitude: longitude - 0.0019,
        phone: '080000000023',
        isOnline: true,
      ),
    ];
  }

  @override
  Future<PanicAlertResultModel> sendPanicAlert({
    required double latitude,
    required double longitude,
    bool isEmergency = true,
    String? selectedMemberId,
    String? note,
  }) async {
    await _delay();
    final now = DateTime.now();
    final alertId = 'SOS-DEMO-${_store.panicAlerts.length + 1}';

    _store.panicAlerts.insert(0, <String, dynamic>{
      'id': _store.panicAlerts.length + 1,
      'alert_id': alertId,
      'reporter_name': _store.activeUser.name,
      'latitude': latitude,
      'longitude': longitude,
      'status': isEmergency ? 'emergency' : 'normal',
      'selected_member_id': selectedMemberId,
      'note': note,
      'created_at': now.toIso8601String(),
    });

    AppLogger.i('[WEB_DEMO_PANIC] Recorded panic alert $alertId');
    return PanicAlertResultModel(
      isSuccess: true,
      alertId: alertId,
      timestamp: now,
      message: isEmergency
          ? 'Sinyal darurat ID $alertId berhasil dikirim ke petugas terdekat.'
          : 'Status darurat telah dinonaktifkan kembali ke kondisi normal.',
    );
  }
}

/// In-memory demo implementation of [ActivationRemoteDatasource].
class WebDemoActivationRemoteDatasource implements ActivationRemoteDatasource {
  WebDemoActivationRemoteDatasource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 100),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  Map<String, dynamic> _submissionToMap(ActivationSubmissionDataModel model) {
    final map = model.toJson();
    map['attachments'] = model.attachments.map((a) => a.toJson()).toList();
    return map;
  }

  List<Map<String, dynamic>> _ensureParticipantSubmissions(
    String participantId,
  ) {
    return _store.activationSubmissionsByParticipant.putIfAbsent(
      participantId,
      () => <Map<String, dynamic>>[
        _submissionToMap(
          ActivationSubmissionDataModel(
            id: 1,
            receiverNik: '3201000000000010',
            receiverName: 'Agus Santoso',
            notes: 'Penyerahan perlengkapan senter dan rompi piket.',
            createdAt: '2026-12-06T09:30:00Z',
            attachments: <ActivationAttachmentModel>[
              ActivationAttachmentModel(
                id: 1,
                submissionId: 1,
                fileName: 'dokumentasi_penyerahan.jpg',
                mimeType: 'image/jpeg',
                fileUrl: WebDemoMediaRegistry.instance.samplePathFor(
                  WebDemoMediaKind.general,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<ActivationRunModel> _seedRuns() {
    return const <ActivationRunModel>[
      ActivationRunModel(
        id: 1,
        province: 'Jawa Barat',
        regency: 'Kota Bandung',
        district: 'Bandung Wetan',
        village: 'Citarum',
        title: 'Pendataan Pos Keamanan & Perlengkapan Regu',
        description:
            'Verifikasi kesiapan pos ronda dan kelengkapan atribut petugas.',
        owner: 'Koordinator Wilayah',
        sourcePriority: 'Tinggi',
        sourceCategory: 'Operasional Wilayah',
        startDate: '2026-12-01',
        dueDate: '2026-12-15',
        status: 'in_progress',
        progressPct: 60,
        targetParticipants: 10,
        targetQuota: 10,
        participantsCount: 6,
      ),
      ActivationRunModel(
        id: 2,
        province: 'Jawa Barat',
        regency: 'Kota Bandung',
        district: 'Coblong',
        village: 'Dago',
        title: 'Sosialisasi Kesiapsiagaan Bencana Lingkungan',
        description:
            'Edukasi jalur evakuasi warga dan pengecekan titik kumpul RW.',
        owner: 'Tim Tanggap Darurat',
        sourcePriority: 'Sedang',
        sourceCategory: 'Edukasi Warga',
        startDate: '2026-11-20',
        dueDate: '2026-12-10',
        status: 'completed',
        progressPct: 100,
        targetParticipants: 5,
        targetQuota: 5,
        participantsCount: 5,
      ),
    ];
  }

  @override
  Future<ActivationRunResponseModel> getActivationRuns({
    int? page,
    int? perPage,
    String? status,
  }) async {
    await _delay();
    var runs = _seedRuns();
    if (status != null && status.trim().isNotEmpty) {
      final target = status.trim().toLowerCase();
      runs = runs
          .where((r) => (r.status ?? '').toLowerCase() == target)
          .toList();
    }

    return ActivationRunResponseModel(
      success: true,
      data: runs,
      meta: ActivationRunMetaModel(
        currentPage: page ?? 1,
        lastPage: 1,
        perPage: perPage ?? 10,
        total: runs.length,
        hasMore: false,
      ),
      message: 'Daftar penugasan berhasil dimuat',
    );
  }

  @override
  Future<List<ActivationSubmissionDataModel>> getActivationSubmissions({
    required String participantId,
  }) async {
    await _delay();
    final list = _ensureParticipantSubmissions(participantId);
    return list.map(ActivationSubmissionDataModel.fromJson).toList();
  }

  @override
  Future<ActivationSubmissionResponseModel> submitActivationReport({
    required String participantId,
    required List<File> attachments,
    String? notes,
    String? receiverNik,
    String? receiverName,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    await _delay();
    final id = _store.nextActivationSubmissionId++;
    final nowIso = DateTime.now().toIso8601String();
    final attachmentModels = attachments.isEmpty
        ? <ActivationAttachmentModel>[
            ActivationAttachmentModel(
              id: id * 10,
              submissionId: id,
              fileName: 'lampiran_demo.jpg',
              mimeType: 'image/jpeg',
              fileUrl: WebDemoMediaRegistry.instance.samplePathFor(
                WebDemoMediaKind.general,
              ),
            ),
          ]
        : attachments
            .asMap()
            .entries
            .map(
              (entry) => ActivationAttachmentModel(
                id: id * 10 + entry.key,
                submissionId: id,
                fileName: entry.value.path.split('/').last,
                mimeType: 'image/jpeg',
                filePath: entry.value.path,
                fileUrl: entry.value.path,
              ),
            )
            .toList();

    final created = ActivationSubmissionDataModel(
      id: id,
      receiverNik: receiverNik,
      receiverName: receiverName,
      notes: notes,
      createdAt: nowIso,
      attachments: attachmentModels,
    );

    final list = _ensureParticipantSubmissions(participantId);
    list.insert(0, _submissionToMap(created));

    return ActivationSubmissionResponseModel(
      success: true,
      data: created,
      meta: ActivationSubmissionMetaModel(
        totalTarget: 10,
        targetDone: list.length,
      ),
      message: 'Laporan penugasan berhasil dikirim',
    );
  }

  @override
  Future<ActivationSubmissionResponseModel> updateActivationReport({
    required int participantId,
    required int submissionId,
    List<File> attachments = const [],
    String? notes,
    String? receiverNik,
    String? receiverName,
    bool skipMediaPreparation = false,
  }) async {
    await _delay();
    final key = participantId.toString();
    final list = _ensureParticipantSubmissions(key);
    final idx = list.indexWhere((item) => item['id'] == submissionId);

    final existing = idx >= 0
        ? ActivationSubmissionDataModel.fromJson(list[idx])
        : ActivationSubmissionDataModel(
            id: submissionId,
            createdAt: DateTime.now().toIso8601String(),
          );

    final updated = existing.copyWith(
      notes: notes ?? existing.notes,
      receiverNik: receiverNik ?? existing.receiverNik,
      receiverName: receiverName ?? existing.receiverName,
    );

    final updatedMap = _submissionToMap(updated);
    if (idx >= 0) {
      list[idx] = updatedMap;
    } else {
      list.insert(0, updatedMap);
    }

    return ActivationSubmissionResponseModel(
      success: true,
      data: updated,
      meta: ActivationSubmissionMetaModel(
        totalTarget: 10,
        targetDone: list.length,
      ),
      message: 'Laporan penugasan berhasil diperbarui',
    );
  }

  @override
  Future<void> deleteActivationReport({
    required int participantId,
    required int submissionId,
  }) async {
    await _delay();
    final list = _ensureParticipantSubmissions(participantId.toString());
    list.removeWhere((item) => item['id'] == submissionId);
  }
}

/// In-memory demo implementation of [DataUpdateRemoteDatasource].
class WebDemoDataUpdateRemoteDatasource implements DataUpdateRemoteDatasource {
  WebDemoDataUpdateRemoteDatasource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 100),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<DataUpdateProfileModel> getDataUpdateProfile() async {
    await _delay();
    final user = _store.activeUser;
    final status = _store.dataUpdateProfile;
    const defaultCoord = DemoLocationProvider.defaultLatLng;

    return DataUpdateProfileModel(
      requiresDataUpdate: status['needs_data_update'] as bool? ?? false,
      needsDataUpdate: status['needs_data_update'] as bool? ?? false,
      isDataUpdated: status['is_data_updated'] as bool? ?? true,
      dataUpdatedAt: user.dataUpdatedAt,
      completionPercentage: status['completion_percentage'] as int? ?? 100,
      ktpPhotoRequired: false,
      profilePicRequired: false,
      coordinatesRequired: false,
      isCoordinateDummy: false,
      canUpdatePosition: true,
      noticeMessage:
          'Periksa kembali kelengkapan data diri Anda sebelum menyimpan.',
      declarationText:
          'Saya menyatakan seluruh data yang diisikan adalah benar dan dapat dipertanggungjawabkan.',
      nik: user.nik,
      name: user.name,
      birthDate: user.birthDate,
      gender: 'laki_laki',
      genderLabel: 'Laki-laki',
      religion: 'Islam',
      religionLabel: 'Islam',
      address: user.address,
      phoneNumber: user.phoneNumber,
      email: user.email,
      existingKtpPhotoUrl: user.ktpPhoto,
      existingProfilePicUrl: user.profilePic,
      provinceId: '32',
      provinceName: 'Jawa Barat',
      regencyId: '3201',
      regencyName: 'Kabupaten Bogor',
      districtId: '320101',
      districtName: 'Cibinong',
      villageId: '32010101',
      villageName: 'Sukamaju',
      latitude: user.latitude ?? defaultCoord.latitude,
      longitude: user.longitude ?? defaultCoord.longitude,
      position: 'Anggota Satlinmas',
    );
  }

  @override
  Future<UserModel> submitDataUpdate(SubmitDataUpdateParams params) async {
    await _delay();
    final nowIso = DateTime.now().toIso8601String();
    final updated = _store.activeUser.copyWith(
      nik: params.nik.trim(),
      name: params.name.trim(),
      birthDate: params.birthDate.trim(),
      address: params.address.trim(),
      phoneNumber: params.phoneNumber.trim(),
      email: params.email.trim(),
      latitude: params.latitude ?? _store.activeUser.latitude,
      longitude: params.longitude ?? _store.activeUser.longitude,
      ktpPhoto: params.ktpPhoto?.path ?? _store.activeUser.ktpPhoto,
      profilePic: params.profilePic?.path ?? _store.activeUser.profilePic,
      needsDataUpdate: false,
      isDataUpdated: true,
      dataUpdatedAt: nowIso,
      completionPercentage: 100,
    );

    _store.updateActiveUser(updated);
    _store.dataUpdateProfile = <String, dynamic>{
      'needs_data_update': false,
      'is_data_updated': true,
      'completion_percentage': 100,
    };

    AppLogger.i('[WEB_DEMO_DATA_UPDATE] Updated profile for ${updated.name}');
    return updated;
  }

  @override
  void cancelPending() {}
}
