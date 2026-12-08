import 'dart:io';

import 'package:akar/features/auth/data/models/auth_model.dart';
import 'package:akar/features/linmas/announcement/data/datasources/announcement_remote_datasource.dart';
import 'package:akar/features/linmas/announcement/data/models/announcement_model.dart';
import 'package:akar/features/masyarakat/complaint/data/datasources/complaint_remote_datasource.dart';
import 'package:akar/features/masyarakat/complaint/data/datasources/location_native_datasource.dart';
import 'package:akar/features/masyarakat/complaint/data/datasources/location_remote_datasource.dart';
import 'package:akar/features/masyarakat/complaint/data/models/complaint_report_model.dart';
import 'package:akar/features/masyarakat/complaint/domain/entities/complaint_category_option.dart';
import 'package:akar/features/masyarakat/complaint/domain/entities/location_suggestion.dart';
import 'package:akar/features/masyarakat/linmas_application/data/datasources/linmas_application_remote_datasource.dart';
import 'package:akar/features/masyarakat/linmas_application/data/models/linmas_application_model.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/entities/linmas_application_entity.dart';
import 'package:akar/features/notifications/data/datasources/notification_remote_datasource.dart';
import 'package:akar/features/notifications/data/models/app_notification_count_model.dart';
import 'package:akar/features/notifications/data/models/app_notification_model.dart';
import 'package:akar/features/notifications/data/models/app_notification_page_model.dart';
import 'package:akar/features/notifications/domain/entities/app_notification_entity.dart';
import 'package:akar/features/survey/data/datasources/survey_remote_datasource.dart';
import 'package:akar/features/survey/data/models/initial_quiz_model.dart';
import 'package:akar/features/survey/data/models/survey_model.dart';
import 'package:akar/features/vouchers/data/datasources/voucher_remote_datasource.dart';
import 'package:akar/features/vouchers/data/models/redeem_voucher_result_model.dart';
import 'package:akar/features/vouchers/data/models/voucher_model.dart';
import 'package:akar/features/vouchers/data/models/voucher_page_model.dart';
import 'package:akar/features/vouchers/data/models/voucher_summary_model.dart';
import 'package:akar/features/vouchers/domain/entities/voucher_status.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:akar/web_demo/services/demo_location_provider.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// In-memory demo datasource for announcements backed by [WebDemoSessionStore].
class WebDemoAnnouncementRemoteDatasource
    implements AnnouncementRemoteDatasource {
  @override
  Future<AnnouncementResponseModel> getAnnouncements({
    String? category,
    bool? isPinned,
    int? page,
    int? perPage,
    String? audience,
  }) async {
    final store = WebDemoSessionStore.instance;
    var filtered = store.announcements.where((item) {
      if (category != null && category.trim().isNotEmpty) {
        final itemCat = (item['category'] ?? '').toString().toLowerCase();
        if (itemCat != category.trim().toLowerCase()) return false;
      }
      if (isPinned != null && (item['is_pinned'] == true) != isPinned) {
        return false;
      }
      return true;
    }).toList();

    final currentPage = (page ?? 1) < 1 ? 1 : (page ?? 1);
    final limit = (perPage ?? 10) < 1 ? 10 : (perPage ?? 10);
    final total = filtered.length;
    final lastPage = total == 0 ? 1 : ((total - 1) ~/ limit) + 1;
    final start = (currentPage - 1) * limit;
    final paged = start >= total
        ? <Map<String, dynamic>>[]
        : filtered.sublist(start, (start + limit).clamp(0, total));

    final models = paged
        .map(
          (m) => AnnouncementModel(
            id: (m['id'] as num?)?.toInt() ?? 0,
            title: (m['title'] ?? '').toString(),
            category: m['category']?.toString(),
            content: m['content']?.toString(),
            coverImage: m['image_url']?.toString(),
            status: 'published',
            isPinned: m['is_pinned'] == true,
            publishedAt: m['published_at']?.toString(),
          ),
        )
        .toList();

    return AnnouncementResponseModel(
      success: true,
      total: total,
      currentPage: currentPage,
      lastPage: lastPage,
      perPage: limit,
      data: models,
    );
  }
}

/// In-memory demo datasource for citizen complaints backed by [WebDemoSessionStore].
class WebDemoComplaintRemoteDatasource implements ComplaintRemoteDatasource {
  @override
  Future<ComplaintReportModel> createComplaint({
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required List<File> attachments,
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    final store = WebDemoSessionStore.instance;
    final maxId = store.complaints.fold<int>(
      100,
      (prev, e) => ((e['id'] as num?)?.toInt() ?? 0) > prev
          ? (e['id'] as num).toInt()
          : prev,
    );
    final nextId = maxId + 1;
    final nowIso = DateTime.now().toIso8601String();
    final photoUrl = WebDemoMediaRegistry.instance.samplePathFor(
      WebDemoMediaKind.complaint,
    );
    final resolvedCategory = (category != null && category.trim().isNotEmpty)
        ? category.trim()
        : 'Infrastruktur';

    final entry = <String, dynamic>{
      'id': nextId,
      'ticket_number': 'ADU-2026-$nextId',
      'title': title.trim(),
      'description': description.trim(),
      'category': resolvedCategory,
      'status': 'submitted',
      'status_label': 'Diterima',
      'latitude': latitude,
      'longitude': longitude,
      'address': address.trim(),
      'photo_url': photoUrl,
      'points_awarded': 25,
      'created_at': nowIso,
      'updated_at': nowIso,
    };

    store.complaints.insert(0, entry);
    AppLogger.d('[WEB_DEMO_COMPLAINT] Created complaint #$nextId');
    return _toReportModel(entry);
  }

  @override
  Future<ComplaintPaginatedModel> getMyComplaints({
    int page = 1,
    int perPage = 15,
    bool isInsidentil = false,
    String? status,
    String? category,
  }) async {
    return _queryComplaints(
      page: page,
      perPage: perPage,
      status: status,
      category: category,
    );
  }

  @override
  Future<List<ComplaintCategoryOption>> getIncidentCategories() async {
    return const <ComplaintCategoryOption>[
      ComplaintCategoryOption(
        id: 1,
        code: 'infrastruktur',
        label: 'Infrastruktur',
      ),
      ComplaintCategoryOption(id: 2, code: 'kebersihan', label: 'Kebersihan'),
      ComplaintCategoryOption(id: 3, code: 'keamanan', label: 'Keamanan'),
      ComplaintCategoryOption(id: 4, code: 'lingkungan', label: 'Lingkungan'),
      ComplaintCategoryOption(id: 5, code: 'sosial', label: 'Sosial'),
    ];
  }

  @override
  Future<ComplaintPaginatedModel> getPublicComplaints({
    int page = 1,
    int perPage = 15,
    String? status,
    String? category,
    String? query,
  }) async {
    return _queryComplaints(
      page: page,
      perPage: perPage,
      status: status,
      category: category,
      query: query,
    );
  }

  @override
  Future<ComplaintReportDetailModel> getComplaintDetail(String id) async {
    final store = WebDemoSessionStore.instance;
    final entry = store.complaints.firstWhere(
      (e) =>
          e['id']?.toString() == id || e['ticket_number']?.toString() == id,
      orElse: () => throw Exception('Laporan aduan tidak ditemukan'),
    );
    final report = _toReportModel(entry);
    final addrText = (entry['address'] ?? '').toString();
    final lat = (entry['latitude'] as num?)?.toDouble();
    final lng = (entry['longitude'] as num?)?.toDouble();

    return ComplaintReportDetailModel(
      complaint: report,
      location: ComplaintLocationModel(
        address: addrText,
        latitude: lat,
        longitude: lng,
      ),
      pointsAwarded: report.pointsAwarded,
      attachments: report.attachments,
      timeline: report.timeline,
    );
  }

  @override
  Future<ComplaintReportModel> updateComplaint({
    required String id,
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    List<File> attachments = const [],
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    bool skipMediaPreparation = false,
  }) async {
    final store = WebDemoSessionStore.instance;
    final index = store.complaints.indexWhere(
      (e) =>
          e['id']?.toString() == id || e['ticket_number']?.toString() == id,
    );
    if (index == -1) {
      throw Exception('Laporan aduan tidak ditemukan');
    }

    final updated = Map<String, dynamic>.from(store.complaints[index])
      ..['title'] = title.trim()
      ..['description'] = description.trim()
      ..['address'] = address.trim()
      ..['latitude'] = latitude
      ..['longitude'] = longitude
      ..['updated_at'] = DateTime.now().toIso8601String();
    if (category != null && category.trim().isNotEmpty) {
      updated['category'] = category.trim();
    }

    store.complaints[index] = updated;
    return _toReportModel(updated);
  }

  @override
  Future<void> deleteComplaint({
    required String id,
    bool isInsidentil = false,
  }) async {
    WebDemoSessionStore.instance.complaints.removeWhere(
      (e) =>
          e['id']?.toString() == id || e['ticket_number']?.toString() == id,
    );
  }

  ComplaintPaginatedModel _queryComplaints({
    required int page,
    required int perPage,
    String? status,
    String? category,
    String? query,
  }) {
    final store = WebDemoSessionStore.instance;
    final q = query?.trim().toLowerCase() ?? '';
    final filtered = store.complaints.where((item) {
      if (status != null && status.trim().isNotEmpty) {
        final itemStatus = (item['status'] ?? '').toString().toLowerCase();
        if (itemStatus != status.trim().toLowerCase()) return false;
      }
      if (category != null && category.trim().isNotEmpty) {
        final itemCat = (item['category'] ?? '').toString().toLowerCase();
        if (itemCat != category.trim().toLowerCase()) return false;
      }
      if (q.isNotEmpty) {
        final haystack =
            '${item['title']} ${item['description']} ${item['address']}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();

    final safePage = page < 1 ? 1 : page;
    final safePerPage = perPage < 1 ? 15 : perPage;
    final total = filtered.length;
    final lastPage = total == 0 ? 1 : ((total - 1) ~/ safePerPage) + 1;
    final start = (safePage - 1) * safePerPage;
    final paged = start >= total
        ? <Map<String, dynamic>>[]
        : filtered.sublist(start, (start + safePerPage).clamp(0, total));

    return ComplaintPaginatedModel(
      data: paged.map(_toReportModel).toList(),
      meta: ComplaintMetaModel(
        currentPage: safePage,
        lastPage: lastPage,
        perPage: safePerPage,
        total: total,
      ),
    );
  }

  ComplaintReportModel _toReportModel(Map<String, dynamic> m) {
    final id = (m['id'] as num?)?.toInt() ?? 0;
    final status = (m['status'] ?? 'submitted').toString();
    final photoUrl = m['photo_url']?.toString() ?? '';
    final createdAt = DateTime.tryParse((m['created_at'] ?? '').toString());
    final updatedAt = DateTime.tryParse((m['updated_at'] ?? '').toString());

    return ComplaintReportModel(
      id: id,
      ticketNumber: (m['ticket_number'] ?? 'ADU-2026-$id').toString(),
      title: (m['title'] ?? '').toString(),
      description: (m['description'] ?? '').toString(),
      status: status,
      statusLabel: (m['status_label'] ?? _statusLabel(status)).toString(),
      category: (m['category'] ?? 'Infrastruktur').toString(),
      address: (m['address'] ?? '').toString(),
      latitude: m['latitude'] as num?,
      longitude: m['longitude'] as num?,
      reportedAt: createdAt,
      updatedAt: updatedAt ?? createdAt,
      pointsAwarded: (m['points_awarded'] as num?)?.toInt() ?? 25,
      attachments: photoUrl.isEmpty
          ? const <ComplaintAttachmentModel>[]
          : <ComplaintAttachmentModel>[
              ComplaintAttachmentModel(mimeType: 'image/webp', url: photoUrl),
            ],
      timeline: <ComplaintTimelineModel>[
        ComplaintTimelineModel(
          type: status,
          description: 'Laporan tercatat di layanan warga',
          actor: const ComplaintActorModel(name: 'Petugas Wilayah'),
          createdAt: createdAt,
        ),
      ],
    );
  }

  String _statusLabel(String status) {
    return switch (status.toLowerCase()) {
      'in_progress' => 'Diproses',
      'resolved' => 'Selesai',
      'rejected' => 'Ditolak',
      _ => 'Diterima',
    };
  }
}

/// In-memory demo location search datasource backed by [DemoLocationProvider].
class WebDemoLocationRemoteDataSource implements LocationRemoteDataSource {
  @override
  Future<List<LocationSuggestion>> fetchSuggestions(String query) async {
    final q = query.trim().toLowerCase();
    final matches = DemoLocationProvider.demoLocations.where((preset) {
      if (q.isEmpty) return true;
      final haystack =
          '${preset.label} ${preset.address.landmarkAddress} ${preset.address.regency}'
              .toLowerCase();
      return haystack.contains(q);
    }).toList();

    final source = matches.isEmpty
        ? DemoLocationProvider.demoLocations
        : matches;

    return source
        .map(
          (preset) => LocationSuggestion(
            displayName: '${preset.label} — ${preset.address.landmarkAddress}',
            latitude: preset.latLng.latitude,
            longitude: preset.latLng.longitude,
          ),
        )
        .toList();
  }
}

/// In-memory demo native geocoding/GPS datasource backed by [DemoLocationProvider].
class WebDemoLocationNativeDataSource implements LocationNativeDataSource {
  @override
  Future<String> getAddressFromLatLng(LatLng position) async {
    final addr = DemoLocationProvider.reverseGeocode(
      position.latitude,
      position.longitude,
    );
    return '${addr.landmarkAddress}, Kel. ${addr.village}, Kec. ${addr.district}, ${addr.regency}';
  }

  @override
  Future<LatLng> getCoordinatesFromAddress(String query) async {
    final q = query.trim().toLowerCase();
    for (final preset in DemoLocationProvider.demoLocations) {
      final haystack =
          '${preset.label} ${preset.address.landmarkAddress} ${preset.address.village} ${preset.address.regency}'
              .toLowerCase();
      if (q.isNotEmpty && haystack.contains(q)) {
        return preset.latLng;
      }
    }
    return DemoLocationProvider.defaultLatLng;
  }

  @override
  Future<LatLng> getCurrentPosition() async {
    return DemoLocationProvider.defaultLatLng;
  }
}

/// In-memory demo datasource for Linmas role applications backed by [WebDemoSessionStore].
class WebDemoLinmasApplicationRemoteDatasource
    implements LinmasApplicationRemoteDatasource {
  @override
  Future<LinmasApplicationModel> getMyApplication() async {
    final apps = WebDemoSessionStore.instance.linmasApplications;
    if (apps.isEmpty) {
      return const LinmasApplicationModel(
        status: 'none',
        canApply: true,
        offerEligible: true,
      );
    }
    return _toModel(apps.last);
  }

  @override
  Future<LinmasApplicationModel> submitApplication(
    SubmitLinmasApplicationParams params,
  ) async {
    final store = WebDemoSessionStore.instance;
    final nextId = store.linmasApplications.length + 1;
    final entry = <String, dynamic>{
      'id': nextId,
      'applicant_name': store.activeUser.name,
      'status': 'pending',
      'province_id': params.provinceId,
      'province_name': 'Jawa Barat',
      'regency_id': params.regencyId,
      'regency_name': 'Kota Bandung',
      'district_id': params.districtId,
      'district_name': 'Bandung Wetan',
      'village_id': params.villageId,
      'village_name': 'Citarum',
      'notes': params.notes?.trim(),
      'submitted_at': DateTime.now().toIso8601String(),
    };
    store.linmasApplications.add(entry);
    AppLogger.d('[WEB_DEMO_LINMAS_APP] Submitted application #$nextId');
    return _toModel(entry);
  }

  @override
  Future<AuthModel> activateLinmasRole({String? deviceId}) async {
    final store = WebDemoSessionStore.instance;
    store.switchRole(WebDemoRole.linmas);
    return AuthModel(
      message: 'Mode petugas berhasil diaktifkan',
      accessToken: 'demo-linmas-token',
      tokenType: 'Bearer',
      user: store.userForRole(WebDemoRole.linmas),
    );
  }

  LinmasApplicationModel _toModel(Map<String, dynamic> m) {
    final rawStatus = (m['status'] ?? 'none').toString();
    final status = rawStatus == 'submitted' ? 'pending' : rawStatus;
    return LinmasApplicationModel(
      status: status,
      canApply: status == 'none' || status == 'rejected',
      offerEligible: true,
      verifiedReportsCount: 3,
      id: (m['id'] as num?)?.toInt(),
      provinceId: m['province_id']?.toString(),
      provinceName: m['province_name']?.toString(),
      regencyId: m['regency_id']?.toString(),
      regencyName: m['regency_name']?.toString(),
      districtId: m['district_id']?.toString(),
      districtName: m['district_name']?.toString(),
      villageId: m['village_id']?.toString(),
      villageName: m['village_name']?.toString(),
      notes: m['notes']?.toString(),
      submittedAt: m['submitted_at']?.toString(),
    );
  }
}

/// In-memory demo datasource for citizen surveys backed by [WebDemoSessionStore].
class WebDemoSurveyRemoteDatasource implements SurveyRemoteDatasource {
  @override
  Future<SurveyListResponseModel> getSurveys({String? period}) async {
    final store = WebDemoSessionStore.instance;
    final items = store.surveys.map((m) {
      final id = (m['id'] as num?)?.toInt() ?? 0;
      final isSubmitted = store.submittedSurveyIds.contains(id);
      return SurveyItemModel(
        id: id,
        title: (m['title'] ?? '').toString(),
        description: m['description']?.toString(),
        period: period ?? '2026-12',
        status: isSubmitted ? 'completed' : (m['status'] ?? 'active').toString(),
        estimatedMinutes: 3,
        questionsCount: 2,
        respondentsCount: 48 + (isSubmitted ? 1 : 0),
        questions: const <SurveyQuestionModel>[
          SurveyQuestionModel(
            id: 1,
            text: 'Bagaimana penilaian Anda terhadap kebersihan lingkungan?',
            type: 'single_choice',
            options: <String>['Sangat Baik', 'Baik', 'Cukup', 'Perlu Perbaikan'],
          ),
          SurveyQuestionModel(
            id: 2,
            text: 'Saran peningkatan layanan warga di wilayah Anda:',
            type: 'text',
          ),
        ],
      );
    }).toList();

    return SurveyListResponseModel(success: true, data: items);
  }

  @override
  Future<bool> submitSurveyAnswers({
    required int surveyId,
    required SurveySubmitRequestModel request,
  }) async {
    final store = WebDemoSessionStore.instance;
    store.submittedSurveyIds.add(surveyId);
    AppLogger.d('[WEB_DEMO_SURVEY] Submitted survey #$surveyId');
    return true;
  }

  @override
  Future<InitialQuizResponseModel> getInitialQuiz() async {
    return const InitialQuizResponseModel(
      success: true,
      hasSubmitted: true,
      isInitialQuizCompleted: true,
      isInitialQuizFilled: true,
      isDataUpdated: true,
      needsDataUpdate: false,
      completionPercentage: 100,
    );
  }

  @override
  Future<bool> submitInitialQuizAnswers(dynamic answers) async {
    return true;
  }
}

/// In-memory demo datasource for notifications backed by [WebDemoSessionStore].
class WebDemoNotificationRemoteDatasource
    implements NotificationRemoteDatasource {
  @override
  Future<AppNotificationPageModel> getNotifications({
    int page = 1,
    int perPage = 20,
    bool unreadOnly = false,
  }) async {
    final store = WebDemoSessionStore.instance;
    final unreadTotal = store.notifications
        .where((n) => n['is_read'] != true)
        .length;

    final filtered = unreadOnly
        ? store.notifications.where((n) => n['is_read'] != true).toList()
        : List<Map<String, dynamic>>.from(store.notifications);

    final safePage = page < 1 ? 1 : page;
    final safePerPage = perPage < 1 ? 20 : perPage;
    final total = filtered.length;
    final lastPage = total == 0 ? 1 : ((total - 1) ~/ safePerPage) + 1;
    final start = (safePage - 1) * safePerPage;
    final paged = start >= total
        ? <Map<String, dynamic>>[]
        : filtered.sublist(start, (start + safePerPage).clamp(0, total));

    final items = paged.map((n) {
      final isRead = n['is_read'] == true;
      final createdAt = DateTime.tryParse((n['created_at'] ?? '').toString());
      return AppNotificationModel(
        id: (n['id'] ?? '').toString(),
        type: 'info',
        kind: 'info',
        severity: NotificationSeverity.normal,
        title: (n['title'] ?? '').toString(),
        body: (n['body'] ?? '').toString(),
        readAt: isRead ? (createdAt ?? DateTime.now()) : null,
        createdAt: createdAt,
      );
    }).toList();

    return AppNotificationPageModel(
      items: items,
      unreadCount: unreadTotal,
      escalationUnreadCount: 0,
      currentPage: safePage,
      lastPage: lastPage,
      perPage: safePerPage,
      total: total,
    );
  }

  @override
  Future<AppNotificationCountModel> getNotificationCount() async {
    final store = WebDemoSessionStore.instance;
    final unread = store.notifications.where((n) => n['is_read'] != true).length;
    return AppNotificationCountModel(
      unreadCount: unread,
      escalationUnreadCount: 0,
      totalCount: store.notifications.length,
    );
  }

  @override
  Future<void> markAsRead(String id) async {
    for (final item in WebDemoSessionStore.instance.notifications) {
      if (item['id']?.toString() == id) {
        item['is_read'] = true;
      }
    }
  }

  @override
  Future<void> markAllAsRead() async {
    for (final item in WebDemoSessionStore.instance.notifications) {
      item['is_read'] = true;
    }
  }
}

/// In-memory demo datasource for vouchers backed by [WebDemoSessionStore].
class WebDemoVoucherRemoteDatasource implements VoucherRemoteDatasource {
  static const int _voucherPointCost = 100;

  @override
  Future<VoucherPageModel> getMyVouchers({
    VoucherStatus? status,
    int page = 1,
    int perPage = 20,
  }) async {
    final store = WebDemoSessionStore.instance;
    final filtered = store.claimedVouchers.where((m) {
      if (status == null) return true;
      return VoucherStatus.fromApi(m['status']?.toString()) == status;
    }).toList();

    final safePage = page < 1 ? 1 : page;
    final safePerPage = perPage < 1 ? 20 : perPage;
    final total = filtered.length;
    final lastPage = total == 0 ? 1 : ((total - 1) ~/ safePerPage) + 1;
    final start = (safePage - 1) * safePerPage;
    final paged = start >= total
        ? <Map<String, dynamic>>[]
        : filtered.sublist(start, (start + safePerPage).clamp(0, total));

    final items = paged.map(VoucherModel.fromJson).toList();
    final currentPoints = store.activeUser.points;

    return VoucherPageModel(
      items: items,
      currentPage: safePage,
      lastPage: lastPage,
      perPage: safePerPage,
      total: total,
      summary: VoucherSummaryModel(
        currentPoints: currentPoints,
        voucherPointCost: _voucherPointCost,
        canRedeem: currentPoints >= _voucherPointCost,
        redeemableCount: currentPoints ~/ _voucherPointCost,
      ),
    );
  }

  @override
  Future<RedeemVoucherResultModel> redeemVoucher({
    String? notes,
    required String idempotencyKey,
  }) async {
    final store = WebDemoSessionStore.instance;
    final user = store.activeUser;
    final currentPoints = user.points;
    final remaining = (currentPoints - _voucherPointCost).clamp(0, 999999);
    store.updateActiveUser(user.copyWith(points: remaining));

    final nextId = store.claimedVouchers.length + 1;
    final now = DateTime.now();
    final voucherMap = <String, dynamic>{
      'id': nextId,
      'code': 'VCR-DEMO-${1000 + nextId}',
      'points_spent': _voucherPointCost,
      'status': VoucherStatus.active.apiValue,
      'notes': notes?.trim(),
      'redeemed_at': now.toIso8601String(),
    };
    store.claimedVouchers.insert(0, voucherMap);
    AppLogger.d('[WEB_DEMO_VOUCHER] Redeemed voucher #$nextId');

    return RedeemVoucherResultModel(
      voucher: VoucherModel.fromJson(voucherMap),
      pointsSpent: _voucherPointCost,
      remainingPoints: remaining,
      message: 'Voucher berhasil ditukar.',
    );
  }
}
