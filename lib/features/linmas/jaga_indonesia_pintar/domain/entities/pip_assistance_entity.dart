import 'package:equatable/equatable.dart';

/// Status kelayakan akun petugas terhadap program PIP pada periode berjalan.
enum PipEligibilityStatus {
  notStarted,
  started,
  eligible,
  notEligible,
}

/// Tahapan siklus hidup penyaluran PIP bagi penerima yang lolos seleksi.
enum PipStage {
  pendingStudentData,
  waitingDecree,
  waitingDisbursement,
  disbursed,
}

/// Jenis dokumen pendukung wajib PIP (konfigurasi bawaan 5 dokumen, diawali Foto Anak).
enum PipDocumentType {
  fotoAnak(
    apiKey: 'foto_anak',
    label: 'Foto Anak / Siswa',
    helperText: 'Pas foto terbaru anak / siswa terlihat jelas',
    isPhotoDocument: true,
  ),
  kartuKeluarga(
    apiKey: 'kartu_keluarga',
    label: 'Kartu Keluarga (KK)',
    helperText: 'Pastikan nama anak dan orang tua terlihat jelas',
  ),
  kartuPelajar(
    apiKey: 'kartu_pelajar',
    label: 'Kartu Pelajar',
    helperText: 'Kartu identitas siswa aktif dari sekolah',
  ),
  sktm(
    apiKey: 'sktm',
    label: 'Surat Keterangan Tidak Mampu (SKTM)',
    helperText: 'Diterbitkan oleh kelurahan atau desa setempat',
  ),
  suratPernyataanSekolah(
    apiKey: 'surat_pernyataan_sekolah',
    label: 'Surat Pernyataan dari Sekolah',
    helperText: 'Surat pernyataan siswa aktif bertanda tangan sekolah',
  );

  final String apiKey;
  final String label;
  final String helperText;
  final bool isPhotoDocument;

  const PipDocumentType({
    required this.apiKey,
    required this.label,
    required this.helperText,
    this.isPhotoDocument = false,
  });

  static PipDocumentType? fromApiKey(String key) {
    final normalized = key.trim().toLowerCase();
    for (final value in PipDocumentType.values) {
      if (value.apiKey == normalized || value.name.toLowerCase() == normalized) {
        return value;
      }
    }
    return null;
  }
}

enum PipDisbursementStatus {
  berhasil('Berhasil'),
  dalamProses('Dalam Proses'),
  menunggu('Menunggu');

  final String label;

  const PipDisbursementStatus(this.label);
}

class PipEducationLevelOption {
  final String code;
  final String displayLabel;

  const PipEducationLevelOption({
    required this.code,
    required this.displayLabel,
  });

  static const List<PipEducationLevelOption> all = [
    PipEducationLevelOption(code: 'SD', displayLabel: 'SD (Sekolah Dasar)'),
    PipEducationLevelOption(
      code: 'SMP',
      displayLabel: 'SMP (Sekolah Menengah Pertama)',
    ),
    PipEducationLevelOption(
      code: 'SMA',
      displayLabel: 'SMA (Sekolah Menengah Atas)',
    ),
    PipEducationLevelOption(
      code: 'SMK',
      displayLabel: 'SMK (Sekolah Menengah Kejuruan)',
    ),
  ];

  static String displayForCode(String code) {
    for (final opt in all) {
      if (opt.code == code) return opt.displayLabel;
    }
    return code;
  }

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
}

class PipEligibilityNotice extends Equatable {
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

  static const PipEligibilityNotice standard = PipEligibilityNotice(
    title: 'Bantuan PIP Anak Petugas',
    summary:
        'Selamat, akun Anda terdaftar sebagai penerima bantuan Program Indonesia Pintar (PIP) untuk anak petugas sebesar Rp 450.000 per semester. Klik Lanjutkan untuk melengkapi data anak dan dokumen pendukung.',
    childSummary: 'Jenjang SD, SMP, SMA, atau SMK aktif',
    termsAndConditions: [
      'Berstatus sebagai petugas Linmas aktif dan terverifikasi pada aplikasi.',
      'Anak terdaftar pada Kartu Keluarga (KK) petugas serta memiliki NISN dan NIK yang valid.',
      'Melampirkan dokumen wajib: Foto Anak / Siswa, Kartu Keluarga (KK), Kartu Pelajar, Surat Keterangan Tidak Mampu (SKTM), dan Surat Pernyataan dari Sekolah.',
      'Setelah data anak dinyatakan valid, penerbitan Surat Keputusan (SK) dan penyaluran dana Rp 450.000 per semester dapat dipantau langsung di menu Status dan Riwayat.',
    ],
  );

  @override
  List<Object?> get props => [title, summary, childSummary, termsAndConditions];
}

class PipStudentProfile extends Equatable {
  final String studentName;
  final String nisn;
  final String nik;
  final String schoolName;
  final String educationLevel;
  final String gradeClass;
  final String parentName;
  final String parentPhone;
  final Map<PipDocumentType, String> documents;
  final Map<PipDocumentType, String> documentFileNames;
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
    this.documentFileNames = const {},
    required this.submittedAt,
  });

  static bool isRemoteUrl(String? value) {
    final trimmed = value?.trim().toLowerCase() ?? '';
    return trimmed.startsWith('http://') || trimmed.startsWith('https://');
  }

  String displayFileNameFor(PipDocumentType doc) {
    final explicit = documentFileNames[doc]?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    final raw = documents[doc]?.trim() ?? '';
    if (raw.isEmpty) return 'Belum diunggah';
    final uri = Uri.tryParse(raw);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      final last = uri.pathSegments.last.trim();
      if (last.isNotEmpty) return last;
    }
    final segments = raw.split(RegExp(r'[/\\]'));
    return segments.isNotEmpty ? segments.last : raw;
  }

  int uploadedCountFor(List<PipDocumentType> requiredDocs) => requiredDocs
      .where((doc) => (documents[doc]?.trim().isNotEmpty ?? false))
      .length;

  bool hasAllDocuments(List<PipDocumentType> requiredDocs) => requiredDocs.every(
    (doc) => (documents[doc]?.trim().isNotEmpty ?? false),
  );

  bool get hasAllRequiredDocuments => hasAllDocuments(PipDocumentType.values);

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

  @override
  List<Object?> get props => [
    studentName,
    nisn,
    nik,
    schoolName,
    educationLevel,
    gradeClass,
    parentName,
    parentPhone,
    documents,
    documentFileNames,
    submittedAt,
  ];
}

class PipDisbursementItem extends Equatable {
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

  @override
  List<Object?> get props => [
    id,
    academicYear,
    semesterLabel,
    amountRupiah,
    dateLabel,
    status,
    note,
  ];
}

class PipAssistanceRecord extends Equatable {
  static const int defaultSemesterAmountRupiah = 450000;

  final PipEligibilityStatus eligibilityStatus;
  final PipStage stage;
  final bool? canEditStudentOverride;
  final String academicYear;
  final int semesterAmountRupiah;
  final List<PipDocumentType> requiredDocuments;
  final PipEligibilityNotice? notice;
  final String? decreeNumber;
  final String? decreeDateLabel;
  final String estimatedDisbursementLabel;
  final PipStudentProfile? student;
  final List<PipDisbursementItem> disbursements;

  const PipAssistanceRecord({
    this.eligibilityStatus = PipEligibilityStatus.eligible,
    required this.stage,
    this.canEditStudentOverride,
    required this.academicYear,
    this.semesterAmountRupiah = defaultSemesterAmountRupiah,
    this.requiredDocuments = PipDocumentType.values,
    this.notice,
    this.decreeNumber,
    this.decreeDateLabel,
    this.estimatedDisbursementLabel = 'Menunggu penerbitan Surat Keputusan',
    this.student,
    this.disbursements = const [],
  });

  bool get isStarted => eligibilityStatus == PipEligibilityStatus.started;

  bool get isEligible => eligibilityStatus == PipEligibilityStatus.eligible;

  bool get canAccessProgramMenus => isStarted || isEligible;

  bool get canEditStudent =>
      canEditStudentOverride ??
      (canAccessProgramMenus &&
          (stage == PipStage.pendingStudentData ||
              stage == PipStage.waitingDecree));

  PipEligibilityNotice get effectiveNotice =>
      notice ?? PipEligibilityNotice.standard;

  int get completedStageNumber {
    switch (stage) {
      case PipStage.pendingStudentData:
        return 1;
      case PipStage.waitingDecree:
        return 2;
      case PipStage.waitingDisbursement:
        return 3;
      case PipStage.disbursed:
        return 4;
    }
  }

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

  PipAssistanceRecord copyWith({
    PipEligibilityStatus? eligibilityStatus,
    PipStage? stage,
    bool? canEditStudentOverride,
    String? academicYear,
    int? semesterAmountRupiah,
    List<PipDocumentType>? requiredDocuments,
    PipEligibilityNotice? notice,
    String? decreeNumber,
    String? decreeDateLabel,
    String? estimatedDisbursementLabel,
    PipStudentProfile? student,
    List<PipDisbursementItem>? disbursements,
  }) {
    return PipAssistanceRecord(
      eligibilityStatus: eligibilityStatus ?? this.eligibilityStatus,
      stage: stage ?? this.stage,
      canEditStudentOverride:
          canEditStudentOverride ?? this.canEditStudentOverride,
      academicYear: academicYear ?? this.academicYear,
      semesterAmountRupiah: semesterAmountRupiah ?? this.semesterAmountRupiah,
      requiredDocuments: requiredDocuments ?? this.requiredDocuments,
      notice: notice ?? this.notice,
      decreeNumber: decreeNumber ?? this.decreeNumber,
      decreeDateLabel: decreeDateLabel ?? this.decreeDateLabel,
      estimatedDisbursementLabel:
          estimatedDisbursementLabel ?? this.estimatedDisbursementLabel,
      student: student ?? this.student,
      disbursements: disbursements ?? this.disbursements,
    );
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

  @override
  List<Object?> get props => [
    eligibilityStatus,
    stage,
    canEditStudentOverride,
    academicYear,
    semesterAmountRupiah,
    requiredDocuments,
    notice,
    decreeNumber,
    decreeDateLabel,
    estimatedDisbursementLabel,
    student,
    disbursements,
  ];
}
