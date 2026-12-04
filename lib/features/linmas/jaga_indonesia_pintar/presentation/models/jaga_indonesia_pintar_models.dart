import 'package:material_ui/material_ui.dart';

enum JipEntryType { report, appreciation }

class JipReportItem {
  final String ticketCode;
  final JipEntryType type;
  final String violationType;
  final String severity;
  final String schoolName;
  final String title;
  final String description;
  final int? rating;
  final String address;
  final double? latitude;
  final double? longitude;
  final bool isAnonymous;
  final String? photoPath;
  final String statusLabel;
  final DateTime createdAt;
  final bool isSample;

  const JipReportItem({
    required this.ticketCode,
    required this.type,
    required this.violationType,
    required this.severity,
    required this.schoolName,
    required this.title,
    required this.description,
    required this.address,
    required this.statusLabel,
    required this.createdAt,
    this.rating,
    this.latitude,
    this.longitude,
    this.isAnonymous = false,
    this.photoPath,
    this.isSample = false,
  });
}

class PipEligibilityNotice {
  final String title;
  final String summary;
  final String childSummary;
  final List<String> termsAndConditions;

  const PipEligibilityNotice({
    required this.title,
    required this.summary,
    required this.childSummary,
    required this.termsAndConditions,
  });

  static const PipEligibilityNotice sample = PipEligibilityNotice(
    title: 'Pemberitahuan PIP Anak Petugas',
    summary:
        'Akun Anda terdaftar sebagai calon penerima notifikasi Program Indonesia Pintar (PIP) untuk anak petugas. Syarat dan ketentuan berlaku.',
    childSummary: 'Jenjang SD/SMP/SMA aktif di wilayah tugas',
    termsAndConditions: [
      'Berstatus sebagai petugas Linmas aktif dan terverifikasi pada aplikasi AKAR.',
      'Anak terdaftar pada Kartu Keluarga (KK) petugas dan memiliki NISN aktif pada jenjang SD, SMP, atau SMA/SMK.',
      'Data penerima diverifikasi secara berkala oleh tim verifikator pendidikan dan instansi terkait.',
      'Pemberitahuan status pencairan dan jadwal penyaluran dikirim melalui pusat notifikasi resmi aplikasi.',
    ],
  );
}

// shortcut: in-memory demo store for Jaga Indonesia Pintar, migrate to Tier 2 BLoC + Repository once API contract is finalized.
class JagaIndonesiaPintarStore extends ValueNotifier<List<JipReportItem>> {
  JagaIndonesiaPintarStore._() : super(_seedItems());

  static final JagaIndonesiaPintarStore instance = JagaIndonesiaPintarStore._();

  static const List<String> violationOptions = [
    'Pungutan Liar / Biaya Tidak Wajar',
    'Potongan atau Hambatan Pencairan PIP',
    'Salah Sasaran Penerima Beasiswa',
    'Fasilitas atau Layanan Sekolah',
    'Lainnya',
  ];

  static const List<String> severityOptions = [
    'Rendah',
    'Sedang',
    'Tinggi',
    'Kritis',
  ];

  int _sequence = 4;

  static List<JipReportItem> _seedItems() => [
    JipReportItem(
      ticketCode: 'JIP-2026-001',
      type: JipEntryType.report,
      violationType: 'Potongan atau Hambatan Pencairan PIP',
      severity: 'Tinggi',
      schoolName: 'SDN Harapan 02',
      title: 'Keterlambatan Informasi Jadwal Aktivasi PIP',
      description:
          'Beberapa wali murid belum menerima surat pengantar aktivasi rekening PIP menjelang batas akhir.',
      address: 'Kec. Coblong, Kota Bandung',
      statusLabel: 'Dalam Verifikasi',
      createdAt: DateTime(2026, 12, 2, 9, 15),
      isSample: true,
    ),
    JipReportItem(
      ticketCode: 'JIP-2026-002',
      type: JipEntryType.appreciation,
      violationType: 'Apresiasi Pelayanan',
      severity: 'Baik',
      schoolName: 'SMPN 5 Nusantara',
      title: 'Pelayanan Informasi Beasiswa Sangat Jelas',
      description:
          'Pihak tata usaha membantu orang tua mengecek status NISN dan jadwal pencairan dengan sabar.',
      rating: 5,
      address: 'Kec. Sukajadi, Kota Bandung',
      statusLabel: 'Terpublikasi',
      createdAt: DateTime(2026, 12, 1, 14, 30),
      isSample: true,
    ),
    JipReportItem(
      ticketCode: 'JIP-2026-003',
      type: JipEntryType.report,
      violationType: 'Fasilitas atau Layanan Sekolah',
      severity: 'Sedang',
      schoolName: 'SDN Mekar Jaya 04',
      title: 'Akses Gerbang Sekolah Rawan Banjir Saat Hujan',
      description:
          'Genangan air di depan gerbang menyulitkan siswa saat jam pulang sekolah.',
      address: 'Kec. Andir, Kota Bandung',
      statusLabel: 'Diterima Satgas',
      isAnonymous: true,
      createdAt: DateTime(2026, 11, 29, 11, 0),
      isSample: true,
    ),
  ];

  void addReport({
    required String violationType,
    required String severity,
    required String schoolName,
    required String title,
    required String description,
    required String address,
    required bool isAnonymous,
    double? latitude,
    double? longitude,
    String? photoPath,
  }) {
    final code = 'JIP-2026-${_sequence.toString().padLeft(3, '0')}';
    _sequence++;
    final item = JipReportItem(
      ticketCode: code,
      type: JipEntryType.report,
      violationType: violationType,
      severity: severity,
      schoolName: schoolName,
      title: title,
      description: description,
      address: address,
      latitude: latitude,
      longitude: longitude,
      isAnonymous: isAnonymous,
      photoPath: photoPath,
      statusLabel: severity == 'Kritis' ? 'Prioritas Kritis' : 'Terkirim',
      createdAt: DateTime.now(),
      isSample: false,
    );
    value = [item, ...value];
  }

  void addAppreciation({
    required String schoolName,
    required String address,
    required int rating,
    required String description,
    double? latitude,
    double? longitude,
    String? photoPath,
  }) {
    final code = 'JIP-2026-${_sequence.toString().padLeft(3, '0')}';
    _sequence++;
    final item = JipReportItem(
      ticketCode: code,
      type: JipEntryType.appreciation,
      violationType: 'Apresiasi Pelayanan',
      severity: 'Baik',
      schoolName: schoolName,
      title: schoolName,
      description: description,
      rating: rating,
      address: address,
      latitude: latitude,
      longitude: longitude,
      photoPath: photoPath,
      statusLabel: 'Menunggu Moderasi',
      createdAt: DateTime.now(),
      isSample: false,
    );
    value = [item, ...value];
  }

  void resetForTest() {
    _sequence = 4;
    value = _seedItems();
  }
}
