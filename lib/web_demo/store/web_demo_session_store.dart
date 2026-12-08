import 'package:akar/features/ai_chat/data/models/ai_chat_models.dart';
import 'package:akar/features/ai_chat/domain/entities/ai_chat_entities.dart';
import 'package:akar/features/auth/data/models/auth_model.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';

/// Available demo personas for the web demo embed runtime.
enum WebDemoRole {
  masyarakat,
  linmas,
}

/// Singleton in-memory session store holding active persona state and
/// fictional Indonesian seed fixtures for all 20+ demo modules.
class WebDemoSessionStore {
  WebDemoSessionStore._() {
    reset();
  }

  static final WebDemoSessionStore instance = WebDemoSessionStore._();

  WebDemoRole _activeRole = WebDemoRole.masyarakat;
  final Map<WebDemoRole, UserModel> _users = <WebDemoRole, UserModel>{};

  bool aiChatEnabled = true;
  final List<AiChatSessionModel> aiChatSessions = <AiChatSessionModel>[];
  final Map<int, List<AiChatMessageModel>> aiChatMessagesBySession =
      <int, List<AiChatMessageModel>>{};
  int nextAiSessionId = 100;
  int nextAiMessageId = 1000;

  final List<Map<String, dynamic>> announcements = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> complaints = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> notifications = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> vouchers = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> claimedVouchers = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> surveys = <Map<String, dynamic>>[];
  final Set<int> submittedSurveyIds = <int>{};
  final List<Map<String, dynamic>> linmasApplications =
      <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> presensiHistory = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> rondaSchedules = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> rondaReports = <Map<String, dynamic>>[];
  Map<String, dynamic> dashboardSummary = <String, dynamic>{};
  Map<String, dynamic> activationStatus = <String, dynamic>{};
  final Map<String, List<Map<String, dynamic>>>
      activationSubmissionsByParticipant =
      <String, List<Map<String, dynamic>>>{};
  int nextActivationSubmissionId = 500;
  Map<String, dynamic> dataUpdateProfile = <String, dynamic>{};
  final List<Map<String, dynamic>> tokohList = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> organisasiList = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> institusiList = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> bankSampahSubmissions =
      <Map<String, dynamic>>[];
  Map<String, dynamic> bankSampahSummary = <String, dynamic>{};
  final List<Map<String, dynamic>> mijelSubmissions = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> jagaTanahReports = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> pipApplications = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> panicAlerts = <Map<String, dynamic>>[];
  final List<Map<String, dynamic>> trackingLocations = <Map<String, dynamic>>[];

  WebDemoRole get activeRole => _activeRole;

  UserModel get activeUser => userForRole(_activeRole);

  void switchRole(WebDemoRole role) {
    _activeRole = role;
    AppLogger.d('[WEB_DEMO_STORE] Switched role to ${role.name}');
  }

  UserModel userForRole(WebDemoRole role) {
    return _users[role] ?? _buildDefaultUser(role);
  }

  void updateActiveUser(UserModel updated) {
    _users[_activeRole] = updated;
  }

  void updateUserForRole(WebDemoRole role, UserModel updated) {
    _users[role] = updated;
  }

  /// Restores all personas, AI chat sessions, and module fixtures to their
  /// clean initial state.
  void reset() {
    _activeRole = WebDemoRole.masyarakat;
    _users
      ..clear()
      ..[WebDemoRole.masyarakat] = _buildDefaultUser(WebDemoRole.masyarakat)
      ..[WebDemoRole.linmas] = _buildDefaultUser(WebDemoRole.linmas);

    _seedAiChat();
    _seedOperationalModules();
    AppLogger.d('[WEB_DEMO_STORE] Session store reset to initial fixtures');
  }

  UserModel _buildDefaultUser(WebDemoRole role) {
    final now = DateTime(2026, 12, 8, 8, 0);
    final photoPath = WebDemoMediaRegistry.instance.samplePathFor(
      WebDemoMediaKind.general,
    );
    final ektpPath = WebDemoMediaRegistry.instance.samplePathFor(
      WebDemoMediaKind.ektp,
    );

    return switch (role) {
      WebDemoRole.masyarakat => UserModel(
          id: 101,
          name: 'Rina Wulandari',
          email: 'rina.wulandari@contoh.id',
          username: 'demo-masyarakat-01',
          phoneNumber: '080000000001',
          nik: '3201000000000001',
          role: 'member',
          latitude: -6.4816,
          longitude: 106.8442,
          createdAt: now,
          updatedAt: now,
          villageMembersId: null,
          isInitialQuizCompleted: true,
          isInitialQuizFilled: true,
          needsDataUpdate: false,
          isDataUpdated: true,
          dataUpdatedAt: '2026-12-01T08:00:00Z',
          completionPercentage: 100,
          birthPlace: 'Bogor',
          birthDate: '1992-05-14',
          address: 'Jl. Melati No. 14, Kel. Sukamaju, Kec. Cibinong',
          profilePic: photoPath,
          ktpPhoto: ektpPath,
          points: 1250,
        ),
      WebDemoRole.linmas => UserModel(
          id: 102,
          name: 'Budi Santoso',
          email: 'budi.santoso@contoh.id',
          username: 'demo-linmas-01',
          phoneNumber: '080000000002',
          nik: '3201000000000002',
          role: 'officer',
          latitude: -6.4824,
          longitude: 106.8458,
          createdAt: now,
          updatedAt: now,
          villageMembersId: 201,
          isInitialQuizCompleted: true,
          isInitialQuizFilled: true,
          needsDataUpdate: false,
          isDataUpdated: true,
          dataUpdatedAt: '2026-12-01T08:00:00Z',
          completionPercentage: 100,
          birthPlace: 'Depok',
          birthDate: '1988-08-17',
          address: 'Pos Ronda RW 04, Kel. Sukamaju, Kec. Cibinong',
          profilePic: photoPath,
          ktpPhoto: ektpPath,
          points: 1850,
        ),
    };
  }

  void _seedAiChat() {
    aiChatEnabled = true;
    nextAiSessionId = 100;
    nextAiMessageId = 1000;

    final sessionOneTime = DateTime(2026, 12, 8, 9, 15);
    aiChatSessions
      ..clear()
      ..addAll(<AiChatSessionModel>[
        AiChatSessionModel(
          id: 1,
          title: 'Panduan Pengaduan Warga',
          createdAt: sessionOneTime,
          updatedAt: sessionOneTime,
        ),
        AiChatSessionModel(
          id: 2,
          title: 'Jadwal Ronda & Pos Keamanan',
          createdAt: sessionOneTime.subtract(const Duration(days: 1)),
          updatedAt: sessionOneTime.subtract(const Duration(days: 1)),
        ),
      ]);

    aiChatMessagesBySession
      ..clear()
      ..[1] = <AiChatMessageModel>[
        AiChatMessageModel(
          id: 11,
          role: AiChatMessageRole.user,
          content: 'Bagaimana cara menyampaikan laporan aduan lingkungan?',
          createdAt: sessionOneTime,
        ),
        AiChatMessageModel(
          id: 12,
          role: AiChatMessageRole.assistant,
          content:
              'Anda dapat membuka menu Aduan Warga, pilih kategori kejadian, lengkapi lokasi serta foto pendukung, lalu kirim laporan untuk ditindaklanjuti oleh petugas wilayah.',
          createdAt: sessionOneTime.add(const Duration(seconds: 2)),
          references: const <AiChatReferenceModel>[
            AiChatReferenceModel(
              title: 'SOP Penanganan Aduan Lingkungan RW 04',
              source: 'Pedoman Layanan Warga',
            ),
          ],
        ),
      ]
      ..[2] = <AiChatMessageModel>[
        AiChatMessageModel(
          id: 21,
          role: AiChatMessageRole.user,
          content: 'Jam berapa jadwal ronda malam dimulai?',
          createdAt: sessionOneTime.subtract(const Duration(days: 1)),
        ),
        AiChatMessageModel(
          id: 22,
          role: AiChatMessageRole.assistant,
          content:
              'Jadwal ronda malam dimulai pukul 22.00 WIB hingga 04.00 WIB dengan pembagian regu di setiap pos keamanan lingkungan.',
          createdAt: sessionOneTime
              .subtract(const Duration(days: 1))
              .add(const Duration(seconds: 2)),
        ),
      ];
  }

  void _seedOperationalModules() {
    final media = WebDemoMediaRegistry.instance;
    final generalPhoto = media.samplePathFor(WebDemoMediaKind.general);
    final complaintPhoto = media.samplePathFor(WebDemoMediaKind.complaint);
    final bansosPhoto = media.samplePathFor(WebDemoMediaKind.bansos);
    final landPhoto = media.samplePathFor(WebDemoMediaKind.land);
    final ektpPhoto = media.samplePathFor(WebDemoMediaKind.ektp);

    announcements
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'title': 'Kerja Bakti Pembersihan Saluran Air RW 04',
          'content':
              'Warga diimbau berpartisipasi dalam kerja bakti kebersihan saluran air pada hari Minggu pukul 07.00 WIB.',
          'category': 'Kegiatan Warga',
          'image_url': generalPhoto,
          'published_at': '2026-12-08T07:00:00Z',
          'is_pinned': true,
        },
        <String, dynamic>{
          'id': 2,
          'title': 'Penyaluran Bantuan Pangan Tahap Akhir',
          'content':
              'Pendataan penerima bantuan pangan dilakukan melalui balai warga dengan membawa kartu identitas resmi.',
          'category': 'Sosial',
          'image_url': bansosPhoto,
          'published_at': '2026-12-07T09:30:00Z',
          'is_pinned': false,
        },
      ]);

    complaints
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 101,
          'title': 'Lampu Penerangan Jalan Padam',
          'description':
              'Lampu PJU di pertigaan Jl. Melati padam sejak dua malam terakhir.',
          'category': 'Infrastruktur',
          'status': 'in_progress',
          'latitude': -6.4819,
          'longitude': 106.8448,
          'address': 'Jl. Melati RT 02/RW 04, Kel. Sukamaju',
          'photo_url': complaintPhoto,
          'created_at': '2026-12-07T19:20:00Z',
        },
        <String, dynamic>{
          'id': 102,
          'title': 'Tumpukan Sampah di Tepi Drainase',
          'description':
              'Perlu pengangkutan sampah ranting setelah hujan deras kemarin sore.',
          'category': 'Kebersihan',
          'status': 'resolved',
          'latitude': -6.4831,
          'longitude': 106.8461,
          'address': 'Jl. Kenanga RT 03/RW 04, Kel. Sukamaju',
          'photo_url': generalPhoto,
          'created_at': '2026-12-05T08:45:00Z',
        },
      ]);

    notifications
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'title': 'Laporan Aduan Ditindaklanjuti',
          'body': 'Laporan Lampu Penerangan Jalan Padam sedang diproses tim.',
          'is_read': false,
          'created_at': '2026-12-08T07:45:00Z',
        },
        <String, dynamic>{
          'id': 2,
          'title': 'Jadwal Ronda Malam Minggu Ini',
          'body': 'Regu A bertugas di Pos Ronda RW 04 mulai pukul 22.00 WIB.',
          'is_read': true,
          'created_at': '2026-12-07T18:00:00Z',
        },
      ]);

    vouchers
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'title': 'Voucher Paket Sembako Hemat',
          'description': 'Potongan harga paket kebutuhan pokok di koperasi warga.',
          'points_required': 500,
          'stock': 25,
          'image_url': bansosPhoto,
        },
        <String, dynamic>{
          'id': 2,
          'title': 'Voucher Pulsa Listrik Prabayar',
          'description': 'Penukaran poin partisipasi warga untuk token listrik.',
          'points_required': 800,
          'stock': 15,
          'image_url': generalPhoto,
        },
      ]);

    claimedVouchers.clear();

    surveys
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'title': 'Survei Kepuasan Layanan Lingkungan',
          'description':
              'Penilaian warga terhadap kebersihan, keamanan, dan penerangan jalan.',
          'status': 'active',
          'points_reward': 100,
        },
      ]);

    submittedSurveyIds.clear();

    linmasApplications
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'applicant_name': 'Rina Wulandari',
          'status': 'submitted',
          'ktp_photo_url': ektpPhoto,
          'submitted_at': '2026-12-06T10:00:00Z',
        },
      ]);

    presensiHistory
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'date': '2026-12-07',
          'shift': 'Malam',
          'check_in_at': '2026-12-07T21:55:00Z',
          'check_out_at': '2026-12-08T04:05:00Z',
          'status': 'present',
          'photo_url': generalPhoto,
        },
      ]);

    rondaSchedules
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'team_name': 'Regu A - RW 04',
          'post_name': 'Pos Ronda Melati',
          'date': '2026-12-08',
          'start_time': '22:00',
          'end_time': '04:00',
        },
      ]);

    rondaReports
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'schedule_id': 1,
          'summary': 'Situasi lingkungan aman, portal utama terkunci pukul 23.00.',
          'photo_url': generalPhoto,
          'reported_at': '2026-12-07T23:30:00Z',
        },
      ]);

    dashboardSummary = <String, dynamic>{
      'total_complaints': 12,
      'resolved_complaints': 9,
      'active_patrols': 3,
      'attendance_rate': 96,
      'points': 1850,
    };

    activationStatus = <String, dynamic>{
      'is_active': true,
      'member_code': 'DEMO-WIL-04',
      'verified_at': '2026-11-15T09:00:00Z',
    };

    dataUpdateProfile = <String, dynamic>{
      'needs_data_update': false,
      'is_data_updated': true,
      'completion_percentage': 100,
    };

    tokohList
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'name': 'H. Ahmad Fauzi',
          'role': 'Ketua RW 04',
          'phone': '080000000011',
          'photo_url': generalPhoto,
        },
      ]);

    organisasiList
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'name': 'Karang Taruna Mekar Jaya',
          'category': 'Kepemudaan',
          'member_count': 42,
        },
      ]);

    institusiList
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'name': 'Posyandu Melati IV',
          'category': 'Kesehatan Masyarakat',
          'address': 'Jl. Melati No. 2, Kel. Sukamaju',
        },
      ]);

    bankSampahSubmissions
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'waste_type': 'Plastik PET',
          'weight_kg': 4.5,
          'points_earned': 90,
          'photo_url': generalPhoto,
          'created_at': '2026-12-06T14:00:00Z',
        },
      ]);

    bankSampahSummary = <String, dynamic>{
      'total_weight_kg': 18.5,
      'total_points': 370,
      'total_transactions': 4,
    };

    mijelSubmissions
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'volume_liters': 3.0,
          'points_earned': 150,
          'status': 'verified',
          'photo_url': generalPhoto,
          'created_at': '2026-12-05T11:20:00Z',
        },
      ]);

    jagaTanahReports
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'title': 'Patok Batas Lahan Blok C-04',
          'category': 'Verifikasi Batas',
          'status': 'verified',
          'latitude': -6.4841,
          'longitude': 106.8472,
          'photo_url': landPhoto,
          'created_at': '2026-12-04T10:15:00Z',
        },
      ]);

    pipApplications
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'student_name': 'Bagas Pratama',
          'school_name': 'SDN Sukamaju 01',
          'status': 'submitted',
          'created_at': '2026-12-03T09:00:00Z',
        },
      ]);

    panicAlerts
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'reporter_name': 'Rina Wulandari',
          'latitude': -6.4816,
          'longitude': 106.8442,
          'status': 'resolved',
          'created_at': '2026-12-02T20:10:00Z',
        },
      ]);

    trackingLocations
      ..clear()
      ..addAll(<Map<String, dynamic>>[
        <String, dynamic>{
          'officer_id': 102,
          'name': 'Budi Santoso',
          'latitude': -6.4824,
          'longitude': 106.8458,
          'updated_at': '2026-12-08T08:00:00Z',
        },
      ]);

    activationSubmissionsByParticipant.clear();
    nextActivationSubmissionId = 500;
  }
}
