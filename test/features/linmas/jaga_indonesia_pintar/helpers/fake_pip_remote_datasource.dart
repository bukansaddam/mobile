import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_assistance_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_complaint_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';

class FakePipRemoteDatasource implements PipRemoteDatasource {
  PipAssistanceModel _record = const PipAssistanceModel(
    eligibilityStatus: PipEligibilityStatus.eligible,
    stage: PipStage.pendingStudentData,
    canEditStudent: true,
    academicYear: '2025/2026',
    semesterAmountRupiah: PipAssistanceRecord.defaultSemesterAmountRupiah,
    requiredDocuments: PipDocumentType.values,
    estimatedDisbursementLabel: 'Rp 450.000 per semester setelah SK terbit',
    disbursements: [],
  );

  List<PipComplaintTicketModel> _tickets = <PipComplaintTicketModel>[];
  int _ticketSequence = 1;
  Object? nextSubmitError;
  Object? nextGetRecordError;
  Object? nextComplaintsError;
  Object? nextDetailError;
  int getRecordCallCount = 0;

  void setRecord(PipAssistanceRecord record) {
    _record = PipAssistanceModel(
      eligibilityStatus: record.eligibilityStatus,
      stage: record.stage,
      canEditStudent: record.canEditStudentOverride,
      academicYear: record.academicYear,
      semesterAmountRupiah: record.semesterAmountRupiah,
      requiredDocuments: record.requiredDocuments,
      notice: record.notice == null
          ? null
          : PipEligibilityNoticeModel(
              title: record.notice!.title,
              summary: record.notice!.summary,
              childSummary: record.notice!.childSummary,
              termsAndConditions: record.notice!.termsAndConditions,
            ),
      decreeNumber: record.decreeNumber,
      decreeDateLabel: record.decreeDateLabel,
      estimatedDisbursementLabel: record.estimatedDisbursementLabel,
      student: record.student == null
          ? null
          : PipStudentProfileModel(
              studentName: record.student!.studentName,
              nisn: record.student!.nisn,
              nik: record.student!.nik,
              schoolName: record.student!.schoolName,
              educationLevel: record.student!.educationLevel,
              gradeClass: record.student!.gradeClass,
              parentName: record.student!.parentName,
              parentPhone: record.student!.parentPhone,
              documents: record.student!.documents,
              documentFileNames: record.student!.documentFileNames,
              submittedAt: record.student!.submittedAt,
            ),
      disbursements: record.disbursements
          .map(
            (d) => PipDisbursementItemModel(
              id: d.id,
              academicYear: d.academicYear,
              semesterLabel: d.semesterLabel,
              amountRupiah: d.amountRupiah,
              dateLabel: d.dateLabel,
              status: d.status,
              note: d.note,
            ),
          )
          .toList(growable: false),
    );
  }

  void setComplaints(List<PipComplaintTicket> tickets) {
    _tickets = tickets
        .map(
          (t) => PipComplaintTicketModel(
            id: t.id.isEmpty ? t.ticketCode : t.id,
            ticketCode: t.ticketCode,
            category: t.category,
            title: t.title,
            description: t.description,
            phoneNumber: t.phoneNumber,
            status: t.status,
            createdAtLabel: t.createdAtLabel,
            attachmentUrl: t.attachmentPath,
            attachmentName: t.attachmentName,
            studentSummary: t.studentSummary,
            adminReply: t.adminReply,
            adminReplyAtLabel: t.adminReplyAtLabel,
            timeline: t.timeline
                .map(
                  (s) => PipComplaintTimelineStepModel(
                    title: s.title,
                    subtitle: s.subtitle,
                    timeLabel: s.timeLabel,
                    isCompleted: s.isCompleted,
                    isActive: s.isActive,
                  ),
                )
                .toList(growable: false),
          ),
        )
        .toList();
  }

  @override
  Future<PipAssistanceModel> getAssistanceRecord() async {
    getRecordCallCount++;
    if (nextGetRecordError != null) {
      final err = nextGetRecordError!;
      nextGetRecordError = null;
      throw err;
    }
    return _record;
  }

  @override
  Future<PipAssistanceModel> submitStudentProfile(
    PipStudentProfile profile, {
    required bool isEdit,
    bool declarationAccepted = true,
  }) async {
    if (nextSubmitError != null) {
      final err = nextSubmitError!;
      nextSubmitError = null;
      throw err;
    }
    final nextStage = _record.stage == PipStage.pendingStudentData
        ? PipStage.waitingDecree
        : _record.stage;
    _record = PipAssistanceModel(
      eligibilityStatus: _record.eligibilityStatus,
      stage: nextStage,
      canEditStudent: true,
      academicYear: _record.academicYear,
      semesterAmountRupiah: _record.semesterAmountRupiah,
      requiredDocuments: _record.requiredDocuments,
      notice: _record.notice,
      decreeNumber: _record.decreeNumber,
      decreeDateLabel: _record.decreeDateLabel,
      estimatedDisbursementLabel: _record.estimatedDisbursementLabel,
      student: PipStudentProfileModel(
        studentName: profile.studentName,
        nisn: profile.nisn,
        nik: profile.nik,
        schoolName: profile.schoolName,
        educationLevel: profile.educationLevel,
        gradeClass: profile.gradeClass,
        parentName: profile.parentName,
        parentPhone: profile.parentPhone,
        documents: profile.documents,
        documentFileNames: profile.documentFileNames,
        submittedAt: profile.submittedAt,
      ),
      disbursements: _record.disbursements,
    );
    return _record;
  }

  @override
  Future<PipComplaintPageModel> getComplaints({
    PipComplaintStatus? status,
    PipComplaintCategory? category,
    String? search,
    int page = 1,
    int perPage = 20,
  }) async {
    if (nextComplaintsError != null) {
      final err = nextComplaintsError!;
      nextComplaintsError = null;
      throw err;
    }

    final openCount = _tickets.where((t) => t.status.isOpen).length;
    final completedCount = _tickets
        .where((t) => t.status == PipComplaintStatus.selesai)
        .length;
    final summary = PipComplaintSummaryModel(
      total: _tickets.length,
      openCount: openCount,
      completedCount: completedCount,
    );

    final query = search?.trim().toLowerCase() ?? '';
    final filtered = _tickets.where((t) {
      if (status != null && t.status != status) return false;
      if (category != null && t.category != category) return false;
      if (query.isNotEmpty) {
        final matchesTitle = t.title.toLowerCase().contains(query);
        final matchesCode = t.ticketCode.toLowerCase().contains(query);
        final matchesDesc = t.description.toLowerCase().contains(query);
        if (!matchesTitle && !matchesCode && !matchesDesc) return false;
      }
      return true;
    }).toList(growable: false);

    final start = (page - 1) * perPage;
    final slice = start >= filtered.length
        ? const <PipComplaintTicketModel>[]
        : filtered.sublist(
            start,
            (start + perPage).clamp(0, filtered.length),
          );
    final lastPage = filtered.isEmpty
        ? 1
        : ((filtered.length + perPage - 1) ~/ perPage);

    return PipComplaintPageModel(
      summary: summary,
      items: slice,
      currentPage: page,
      lastPage: lastPage,
      perPage: perPage,
      total: filtered.length,
      hasMore: page < lastPage,
    );
  }

  @override
  Future<PipComplaintTicketModel> getComplaintDetail(String id) async {
    if (nextDetailError != null) {
      final err = nextDetailError!;
      nextDetailError = null;
      throw err;
    }
    return _tickets.firstWhere((t) => t.id == id || t.ticketCode == id);
  }

  @override
  Future<PipComplaintTicketModel> createComplaint({
    required PipComplaintCategory category,
    required String title,
    required String description,
    required String phoneNumber,
    String? attachmentPath,
    String? studentSummary,
  }) async {
    final id = _ticketSequence.toString();
    final code = '#PIP-2026-${_ticketSequence.toString().padLeft(3, '0')}';
    _ticketSequence++;
    final created = PipComplaintTicketModel(
      id: id,
      ticketCode: code,
      category: category,
      title: title,
      description: description,
      phoneNumber: phoneNumber,
      status: PipComplaintStatus.terkirim,
      createdAtLabel: 'Hari ini · 10:00 WIB',
      attachmentUrl: attachmentPath,
      studentSummary: studentSummary,
      timeline: [
        PipComplaintTimelineStepModel(
          title: 'Pengaduan Terkirim',
          subtitle: 'Tiket $code diterima sistem layanan PIP.',
          timeLabel: '10:00',
          isCompleted: true,
          isActive: false,
        ),
        const PipComplaintTimelineStepModel(
          title: 'Ditinjau Admin PIP',
          subtitle: 'Menunggu peninjauan oleh Tim Layanan PIP.',
          timeLabel: 'Menunggu',
          isCompleted: false,
          isActive: true,
        ),
      ],
    );
    _tickets = [created, ..._tickets];
    return created;
  }

  @override
  void cancelPending() {}
}
