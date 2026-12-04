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
    title: 'Bantuan PIP Anak Petugas',
    summary:
        'Selamat, akun Anda terdaftar sebagai penerima bantuan Program Indonesia Pintar (PIP) untuk anak petugas sebesar Rp 450.000 per semester. Klik Lanjutkan untuk melengkapi data anak dan dokumen pendukung.',
    childSummary: 'Jenjang SD, SMP, SMA, atau SMK aktif',
    termsAndConditions: [
      'Berstatus sebagai petugas Linmas aktif dan terverifikasi pada aplikasi AKAR.',
      'Anak terdaftar pada Kartu Keluarga (KK) petugas serta memiliki NISN dan NIK yang valid.',
      'Melampirkan 4 dokumen wajib: Kartu Keluarga (KK), Kartu Pelajar, Surat Keterangan Tidak Mampu (SKTM), dan Surat Pernyataan dari Sekolah.',
      'Setelah data anak dinyatakan valid, penerbitan Surat Keputusan (SK) dan penyaluran dana Rp 450.000 per semester dapat dipantau langsung di menu Status dan Riwayat.',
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

/// Tahapan alur bantuan PIP Anak Petugas Linmas.
enum PipStage {
  pendingStudentData,
  waitingDecree,
  waitingDisbursement,
  disbursed,
}

/// Empat dokumen pendukung wajib untuk pengajuan PIP Anak Petugas.
enum PipDocumentType {
  kartuKeluarga(
    label: 'Kartu Keluarga (KK)',
    helperText: 'Pastikan nama anak dan orang tua terlihat jelas',
  ),
  kartuPelajar(
    label: 'Kartu Pelajar',
    helperText: 'Kartu identitas siswa aktif dari sekolah',
  ),
  sktm(
    label: 'Surat Keterangan Tidak Mampu (SKTM)',
    helperText: 'Diterbitkan oleh kelurahan atau desa setempat',
  ),
  suratPernyataanSekolah(
    label: 'Surat Pernyataan dari Sekolah',
    helperText: 'Surat pernyataan siswa aktif bertanda tangan sekolah',
  );

  final String label;
  final String helperText;

  const PipDocumentType({required this.label, required this.helperText});
}

enum PipDisbursementStatus {
  berhasil('Berhasil'),
  dalamProses('Dalam Proses'),
  menunggu('Menunggu');

  final String label;

  const PipDisbursementStatus(this.label);
}

class PipStudentProfile {
  final String studentName;
  final String nisn;
  final String nik;
  final String schoolName;
  final String educationLevel;
  final String gradeClass;
  final String parentName;
  final String parentPhone;
  final Map<PipDocumentType, String> documents;
  final DateTime submittedAt;

  const PipStudentProfile({
    required this.studentName,
    required this.nisn,
    required this.nik,
    required this.schoolName,
    required this.educationLevel,
    required this.gradeClass,
    required this.parentName,
    required this.parentPhone,
    required this.documents,
    required this.submittedAt,
  });

  bool get hasAllRequiredDocuments => PipDocumentType.values.every(
    (doc) => (documents[doc]?.trim().isNotEmpty ?? false),
  );

  String get initials {
    final parts = studentName
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts[1].substring(0, 1)}'
        .toUpperCase();
  }
}

class PipDisbursementItem {
  final String id;
  final String academicYear;
  final String semesterLabel;
  final int amountRupiah;
  final String dateLabel;
  final PipDisbursementStatus status;
  final String? note;

  const PipDisbursementItem({
    required this.id,
    required this.academicYear,
    required this.semesterLabel,
    this.amountRupiah = PipAssistanceRecord.defaultSemesterAmountRupiah,
    required this.dateLabel,
    required this.status,
    this.note,
  });
}

class PipAssistanceRecord {
  static const int defaultSemesterAmountRupiah = 450000;

  final PipStage stage;
  final String academicYear;
  final int semesterAmountRupiah;
  final String? decreeNumber;
  final String? decreeDateLabel;
  final String estimatedDisbursementLabel;
  final PipStudentProfile? student;
  final List<PipDisbursementItem> disbursements;

  const PipAssistanceRecord({
    required this.stage,
    required this.academicYear,
    this.semesterAmountRupiah = defaultSemesterAmountRupiah,
    this.decreeNumber,
    this.decreeDateLabel,
    this.estimatedDisbursementLabel = 'Menunggu penerbitan Surat Keputusan',
    this.student,
    this.disbursements = const [],
  });

  bool get canEditStudent =>
      stage == PipStage.pendingStudentData || stage == PipStage.waitingDecree;

  String get stageBadgeLabel {
    switch (stage) {
      case PipStage.pendingStudentData:
        return 'Perlu Lengkapi Data';
      case PipStage.waitingDecree:
        return 'Menunggu SK';
      case PipStage.waitingDisbursement:
        return 'Menunggu Penyaluran';
      case PipStage.disbursed:
        return 'Dana Tersalurkan';
    }
  }

  static String formatRupiah(int amount) {
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final fromRight = digits.length - i;
      buffer.write(digits[i]);
      if (fromRight > 1 && fromRight % 3 == 1) {
        buffer.write('.');
      }
    }
    return amount < 0 ? '-Rp $buffer' : 'Rp $buffer';
  }
}

// shortcut: in-memory PIP assistance store, migrate to Tier 2 BLoC + Repository once PIP backend API is finalized.
class PipAssistanceStore extends ValueNotifier<PipAssistanceRecord> {
  PipAssistanceStore._() : super(_initialRecord());

  static final PipAssistanceStore instance = PipAssistanceStore._();

  static const List<String> educationLevels = ['SD', 'SMP', 'SMA', 'SMK'];

  static List<String> gradesForLevel(String level) {
    switch (level) {
      case 'SD':
        return const ['1', '2', '3', '4', '5', '6'];
      case 'SMP':
        return const ['7', '8', '9'];
      case 'SMA':
      case 'SMK':
        return const ['10', '11', '12'];
      default:
        return const ['1', '2', '3', '4', '5', '6'];
    }
  }

  static PipAssistanceRecord _initialRecord() => const PipAssistanceRecord(
    stage: PipStage.pendingStudentData,
    academicYear: '2025/2026',
    semesterAmountRupiah: PipAssistanceRecord.defaultSemesterAmountRupiah,
    estimatedDisbursementLabel: 'Rp 450.000 per semester setelah SK terbit',
  );

  void submitStudentProfile(PipStudentProfile profile) {
    value = PipAssistanceRecord(
      stage: PipStage.waitingDecree,
      academicYear: value.academicYear,
      semesterAmountRupiah: value.semesterAmountRupiah,
      decreeNumber: value.decreeNumber,
      decreeDateLabel: value.decreeDateLabel,
      estimatedDisbursementLabel: 'Rp 450.000 per semester setelah SK terbit',
      student: profile,
      disbursements: value.disbursements,
    );
  }

  void updateStudentProfile(PipStudentProfile profile) {
    final nextStage = value.stage == PipStage.pendingStudentData
        ? PipStage.waitingDecree
        : value.stage;
    value = PipAssistanceRecord(
      stage: nextStage,
      academicYear: value.academicYear,
      semesterAmountRupiah: value.semesterAmountRupiah,
      decreeNumber: value.decreeNumber,
      decreeDateLabel: value.decreeDateLabel,
      estimatedDisbursementLabel: value.estimatedDisbursementLabel,
      student: profile,
      disbursements: value.disbursements,
    );
  }

  void setRecordForTest(PipAssistanceRecord record) {
    value = record;
  }

  void resetForTest() {
    value = _initialRecord();
  }
}
