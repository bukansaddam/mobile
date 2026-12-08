import 'package:flutter/foundation.dart';

/// Web-demo compile-time stub for [ApiConstants].
///
/// Contains zero production hostnames, zero XOR-encoded endpoint bytes,
/// and zero backend route paths.
class ApiConstants {
  ApiConstants._();

  static String? _baseUrlOverrideForTest;

  @visibleForTesting
  static void setBaseUrlOverrideForTest(String? url) {
    _baseUrlOverrideForTest = url;
  }

  static String resolveBaseUrl({
    required String fallback,
    String? override,
  }) {
    final trimmed = override?.trim() ?? '';
    if (trimmed.isEmpty) return fallback;
    return trimmed.replaceFirst(RegExp(r'/+$'), '');
  }

  static String get baseUrl =>
      resolveBaseUrl(fallback: '', override: _baseUrlOverrideForTest);

  // Auth
  static const String loginMember = '';
  static const String loginOfficer = '';
  static const String register = '';
  static const String registerPublic = '';
  static const String refreshToken = '';
  static const String registerOtpSend = '';
  static const String me = '';
  static const String authDeviceId = '';

  // OCR
  static const String ocrScan = '';

  // News / Announcement
  static const String news = '';

  // Reports
  static const String reports = '';
  static const String incidentReports = '';
  static String incidentReportDetail(dynamic id) => '';
  static const String incidentReportsMe = '';
  static const String jagaTanahReports = '';
  static const String jagaTanahReportsMe = '';
  static String jagaTanahReportDetail(dynamic id) => '';
  static const String reportsMe = '';
  static String reportDetail(dynamic id) => '';

  // Surveys
  static const String surveys = '';
  static const String initialQuiz = '';

  // Activations
  static const String activationRuns = '';
  static String participantSubmissions(dynamic id) => '';
  static String participantSubmissionDetail(
    dynamic participantId,
    dynamic submissionId,
  ) => '';

  // Tracking
  static const String position = '';
  static const String tracking = '';

  // Demografi
  static const String figureOrganizations = '';
  static String figureOrganizationDetail(dynamic id) => '';
  static const String figures = '';
  static String figureDetail(dynamic id) => '';
  static const String figureInstitutions = '';
  static String figureInstitutionDetail(dynamic id) => '';

  // Master Categories
  static const String categories = '';

  // Baseline Regions
  static const String baselineRegions = '';
  static const String baselineRegionVillages = '';

  // Speech-to-Text
  static const String speechTranscribe = '';

  // App Version
  static const String appVersion = '';

  // Bank Sampah
  static const String bankSampahMyDeposits = '';
  static const String bankSampahDeposits = '';
  static String bankSampahDepositDetail(dynamic id) => '';
  static const String bankSampahMap = '';
  static const String dashboardMember = '';

  // Daily Reports
  static const String dailyReports = '';

  // Emergency / SOS
  static const String emergencyStatus = '';
  static const String emergencyStatusMe = '';
  static const String villageMembersNearby = '';

  // Notifications
  static const String notifications = '';
  static const String notificationsCount = '';
  static const String notificationsReadAll = '';
  static String notificationRead(String id) => '';

  // Vouchers
  static const String vouchersMe = '';
  static const String vouchersRedeem = '';

  // AI Chat
  static const String aiChatStatus = '';
  static const String aiChatMessages = '';
  static const String aiChatSessions = '';
  static String aiChatSessionDetail(int id) => '';

  // Linmas Application
  static const String linmasApplications = '';
  static const String linmasApplicationMe = '';
  static const String linmasApplicationActivate = '';

  // Officer Data Update
  static const String officerDataUpdate = '';

  // Jaga Indonesia Pintar (PIP)
  static const String pipMe = '';
  static const String pipStudent = '';
  static const String pipComplaints = '';
  static String pipComplaintDetail(dynamic id) => '';

  // Mijel
  static const String mijelMyDeposits = '';
  static const String mijelLocations = '';
  static const String mijelDeposits = '';
  static String mijelDepositDetail(dynamic id) => '';

  // Bansos (Lapor Terima Bantuan Sosial)
  static const String bansosPrograms = '';
  static const String bansosGivers = '';
  static const String bansosReceipts = '';
  static String bansosProgramDetail(dynamic programId) => '';
  static String bansosProgramReceipts(dynamic programId) => '';
  static String bansosReceiptDetail(dynamic receiptId) => '';

  // Jaga Incinerator
  static const String incineratorUnits = '';
  static const String incineratorReportsMe = '';
  static const String incineratorReports = '';
  static String incineratorReportDetail(dynamic id) => '';

  // Jaga Budidaya Ikan
  static const String budidayaIkanSites = '';
  static const String budidayaIkanReportsMe = '';
  static const String budidayaIkanReports = '';
  static String budidayaIkanReportDetail(dynamic id) => '';
}
