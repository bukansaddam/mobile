import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';

class PipEligibilityNoticeModel {
  final String title;
  final String summary;
  final String childSummary;
  final List<String> termsAndConditions;

  const PipEligibilityNoticeModel({
    required this.title,
    required this.summary,
    required this.childSummary,
    required this.termsAndConditions,
  });

  factory PipEligibilityNoticeModel.fromJson(Map<String, dynamic> json) {
    const fallback = PipEligibilityNotice.standard;
    final rawTerms = json['terms_and_conditions'];
    final terms = rawTerms is List
        ? rawTerms
              .map((e) => e?.toString().trim() ?? '')
              .where((e) => e.isNotEmpty)
              .toList(growable: false)
        : const <String>[];

    final title = _nonEmptyString(json['title']) ?? fallback.title;
    final summary = _nonEmptyString(json['summary']) ?? fallback.summary;
    final childSummary =
        _nonEmptyString(json['child_summary']) ?? fallback.childSummary;

    return PipEligibilityNoticeModel(
      title: title,
      summary: summary,
      childSummary: childSummary,
      termsAndConditions: terms.isNotEmpty
          ? terms
          : fallback.termsAndConditions,
    );
  }
}

class PipStudentProfileModel {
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

  const PipStudentProfileModel({
    required this.studentName,
    required this.nisn,
    required this.nik,
    required this.schoolName,
    required this.educationLevel,
    required this.gradeClass,
    required this.parentName,
    required this.parentPhone,
    required this.documents,
    required this.documentFileNames,
    required this.submittedAt,
  });

  factory PipStudentProfileModel.fromJson(Map<String, dynamic> json) {
    final docs = <PipDocumentType, String>{};
    final names = <PipDocumentType, String>{};
    final rawDocs = json['documents'];
    if (rawDocs is Map) {
      for (final entry in rawDocs.entries) {
        final docType = PipDocumentType.fromApiKey(entry.key.toString());
        if (docType == null) continue;
        final value = entry.value;
        if (value is String && value.trim().isNotEmpty) {
          docs[docType] = value.trim();
        } else if (value is Map) {
          final url = _nonEmptyString(value['file_url'] ?? value['url']);
          if (url != null) {
            docs[docType] = url;
          }
          final fileName = _nonEmptyString(value['file_name'] ?? value['name']);
          if (fileName != null) {
            names[docType] = fileName;
          }
        }
      }
    }

    final parsedDate =
        DateTime.tryParse(json['submitted_at']?.toString() ?? '') ??
        DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
        DateTime.now();

    return PipStudentProfileModel(
      studentName: (json['student_name'] ?? '').toString().trim(),
      nisn: (json['nisn'] ?? '').toString().trim(),
      nik: (json['nik'] ?? '').toString().trim(),
      schoolName: (json['school_name'] ?? '').toString().trim(),
      educationLevel: (json['education_level'] ?? 'SD').toString().trim(),
      gradeClass: (json['grade_class'] ?? '1').toString().trim(),
      parentName: (json['parent_name'] ?? '').toString().trim(),
      parentPhone: (json['parent_phone'] ?? '').toString().trim(),
      documents: Map<PipDocumentType, String>.unmodifiable(docs),
      documentFileNames: Map<PipDocumentType, String>.unmodifiable(names),
      submittedAt: parsedDate,
    );
  }
}

class PipDisbursementItemModel {
  final String id;
  final String academicYear;
  final String semesterLabel;
  final int amountRupiah;
  final String dateLabel;
  final PipDisbursementStatus status;
  final String? note;

  const PipDisbursementItemModel({
    required this.id,
    required this.academicYear,
    required this.semesterLabel,
    required this.amountRupiah,
    required this.dateLabel,
    required this.status,
    this.note,
  });

  factory PipDisbursementItemModel.fromJson(Map<String, dynamic> json) {
    return PipDisbursementItemModel(
      id: (json['id'] ?? '').toString().trim(),
      academicYear: (json['academic_year'] ?? '').toString().trim(),
      semesterLabel: (json['semester_label'] ?? '').toString().trim(),
      amountRupiah:
          _parseInt(json['amount_rupiah']) ??
          PipAssistanceRecord.defaultSemesterAmountRupiah,
      dateLabel:
          _nonEmptyString(json['date_label']) ??
          _nonEmptyString(json['disbursed_at']) ??
          '-',
      status: _parseDisbursementStatus(json['status']?.toString()),
      note: _nonEmptyString(json['note']),
    );
  }
}

class PipAssistanceModel {
  final PipEligibilityStatus eligibilityStatus;
  final PipStage stage;
  final bool? canEditStudent;
  final String academicYear;
  final int semesterAmountRupiah;
  final List<PipDocumentType> requiredDocuments;
  final PipEligibilityNoticeModel? notice;
  final String? decreeNumber;
  final String? decreeDateLabel;
  final String estimatedDisbursementLabel;
  final PipStudentProfileModel? student;
  final List<PipDisbursementItemModel> disbursements;

  const PipAssistanceModel({
    required this.eligibilityStatus,
    required this.stage,
    required this.canEditStudent,
    required this.academicYear,
    required this.semesterAmountRupiah,
    required this.requiredDocuments,
    this.notice,
    this.decreeNumber,
    this.decreeDateLabel,
    required this.estimatedDisbursementLabel,
    this.student,
    required this.disbursements,
  });

  factory PipAssistanceModel.fromJson(Map<String, dynamic> json) {
    final parsedRequiredDocs = <PipDocumentType>[];
    final rawReqDocs = json['required_documents'];
    if (rawReqDocs is List) {
      for (final item in rawReqDocs) {
        final rawKey = item is Map
            ? (item['type'] ?? item['code'] ?? '').toString()
            : item?.toString() ?? '';
        final docType = PipDocumentType.fromApiKey(rawKey);
        if (docType != null && !parsedRequiredDocs.contains(docType)) {
          parsedRequiredDocs.add(docType);
        }
      }
    }

    final rawNotice = json['notice'];
    final rawStudent = json['student'];
    final rawDisbursements = json['disbursements'];

    return PipAssistanceModel(
      eligibilityStatus: _parseEligibilityStatus(
        json['eligibility_status']?.toString(),
      ),
      stage: _parseStage(json['stage']?.toString()),
      canEditStudent: json['can_edit_student'] is bool
          ? json['can_edit_student'] as bool
          : null,
      academicYear: _nonEmptyString(json['academic_year']) ?? '-',
      semesterAmountRupiah:
          _parseInt(json['semester_amount_rupiah']) ??
          PipAssistanceRecord.defaultSemesterAmountRupiah,
      requiredDocuments: parsedRequiredDocs.isNotEmpty
          ? List<PipDocumentType>.unmodifiable(parsedRequiredDocs)
          : PipDocumentType.values,
      notice: rawNotice is Map
          ? PipEligibilityNoticeModel.fromJson(
              Map<String, dynamic>.from(rawNotice),
            )
          : null,
      decreeNumber: _nonEmptyString(json['decree_number']),
      decreeDateLabel:
          _nonEmptyString(json['decree_date_label']) ??
          _nonEmptyString(json['decree_date']),
      estimatedDisbursementLabel:
          _nonEmptyString(json['estimated_disbursement_label']) ??
          'Menunggu penerbitan Surat Keputusan',
      student: rawStudent is Map
          ? PipStudentProfileModel.fromJson(
              Map<String, dynamic>.from(rawStudent),
            )
          : null,
      disbursements: rawDisbursements is List
          ? rawDisbursements
                .whereType<Map>()
                .map(
                  (e) => PipDisbursementItemModel.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                )
                .toList(growable: false)
          : const <PipDisbursementItemModel>[],
    );
  }
}

extension PipAssistanceModelMapper on PipAssistanceModel {
  PipAssistanceRecord toEntity() => PipAssistanceRecord(
    eligibilityStatus: eligibilityStatus,
    stage: stage,
    canEditStudentOverride: canEditStudent,
    academicYear: academicYear,
    semesterAmountRupiah: semesterAmountRupiah,
    requiredDocuments: requiredDocuments,
    notice: notice?.toEntity(),
    decreeNumber: decreeNumber,
    decreeDateLabel: decreeDateLabel,
    estimatedDisbursementLabel: estimatedDisbursementLabel,
    student: student?.toEntity(),
    disbursements: disbursements
        .map((e) => e.toEntity())
        .toList(growable: false),
  );
}

extension PipEligibilityNoticeModelMapper on PipEligibilityNoticeModel {
  PipEligibilityNotice toEntity() => PipEligibilityNotice(
    title: title,
    summary: summary,
    childSummary: childSummary,
    termsAndConditions: termsAndConditions,
  );
}

extension PipStudentProfileModelMapper on PipStudentProfileModel {
  PipStudentProfile toEntity() => PipStudentProfile(
    studentName: studentName,
    nisn: nisn,
    nik: nik,
    schoolName: schoolName,
    educationLevel: educationLevel,
    gradeClass: gradeClass,
    parentName: parentName,
    parentPhone: parentPhone,
    documents: documents,
    documentFileNames: documentFileNames,
    submittedAt: submittedAt,
  );
}

extension PipDisbursementItemModelMapper on PipDisbursementItemModel {
  PipDisbursementItem toEntity() => PipDisbursementItem(
    id: id,
    academicYear: academicYear,
    semesterLabel: semesterLabel,
    amountRupiah: amountRupiah,
    dateLabel: dateLabel,
    status: status,
    note: note,
  );
}

String? _nonEmptyString(dynamic value) {
  if (value == null) return null;
  final trimmed = value.toString().trim();
  return trimmed.isEmpty ? null : trimmed;
}

int? _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

PipEligibilityStatus _parseEligibilityStatus(String? raw) {
  switch (raw?.trim().toLowerCase()) {
    case 'not_started':
      return PipEligibilityStatus.notStarted;
    case 'started':
      return PipEligibilityStatus.started;
    case 'eligible':
      return PipEligibilityStatus.eligible;
    case 'not_eligible':
    default:
      return PipEligibilityStatus.notEligible;
  }
}

PipStage _parseStage(String? raw) {
  switch (raw?.trim().toLowerCase()) {
    case 'waiting_decree':
      return PipStage.waitingDecree;
    case 'waiting_disbursement':
      return PipStage.waitingDisbursement;
    case 'disbursed':
      return PipStage.disbursed;
    case 'pending_student_data':
    default:
      return PipStage.pendingStudentData;
  }
}

PipDisbursementStatus _parseDisbursementStatus(String? raw) {
  switch (raw?.trim().toLowerCase()) {
    case 'berhasil':
      return PipDisbursementStatus.berhasil;
    case 'dalam_proses':
      return PipDisbursementStatus.dalamProses;
    case 'menunggu':
    default:
      return PipDisbursementStatus.menunggu;
  }
}
