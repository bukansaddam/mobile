import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_assistance_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_complaint_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_assistance_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_complaint_model.dart';

class _StubPipRemote implements PipRemoteDatasource {
  PipAssistanceModel _record = const PipAssistanceModel(
    eligibilityStatus: PipEligibilityStatus.eligible,
    stage: PipStage.pendingStudentData,
    canEditStudent: true,
    academicYear: '2025/2026',
    semesterAmountRupiah: 450000,
    requiredDocuments: PipDocumentType.values,
    estimatedDisbursementLabel: 'Rp 450.000 per semester',
    disbursements: [],
  );
  final List<PipComplaintTicketModel> _tickets = [];
  Object? nextSubmitError;

  @override
  Future<PipAssistanceModel> getAssistanceRecord() async => _record;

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
    _record = PipAssistanceModel(
      eligibilityStatus: _record.eligibilityStatus,
      stage: PipStage.waitingDecree,
      canEditStudent: true,
      academicYear: _record.academicYear,
      semesterAmountRupiah: _record.semesterAmountRupiah,
      requiredDocuments: _record.requiredDocuments,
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
      disbursements: const [],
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
  }) async => PipComplaintPageModel(
    summary: PipComplaintSummaryModel(
      total: _tickets.length,
      openCount: _tickets.where((t) => t.status.isOpen).length,
      completedCount: _tickets.where((t) => t.status == PipComplaintStatus.selesai).length,
    ),
    items: List.unmodifiable(_tickets),
    currentPage: page,
    lastPage: 1,
    perPage: perPage,
    total: _tickets.length,
    hasMore: false,
  );

  @override
  Future<PipComplaintTicketModel> getComplaintDetail(String id) async =>
      _tickets.firstWhere((t) => t.id == id);

  @override
  Future<PipComplaintTicketModel> createComplaint({
    required PipComplaintCategory category,
    required String title,
    required String description,
    required String phoneNumber,
    String? attachmentPath,
    String? studentSummary,
  }) async {
    final t = PipComplaintTicketModel(
      id: '1',
      ticketCode: '#PIP-2026-001',
      category: category,
      title: title,
      description: description,
      phoneNumber: phoneNumber,
      status: PipComplaintStatus.terkirim,
      createdAtLabel: 'Hari ini · 10:00 WIB',
      attachmentUrl: attachmentPath,
      studentSummary: studentSummary,
      timeline: const [],
    );
    _tickets.insert(0, t);
    return t;
  }

  @override
  void cancelPending() {}
}

void main() {
  group('PIP Data Layer (RemoteDatasource & Repositories)', () {
    late _StubPipRemote remoteDatasource;
    late PipAssistanceRepositoryImpl assistanceRepo;
    late PipComplaintRepositoryImpl complaintRepo;

    setUp(() {
      remoteDatasource = _StubPipRemote();
      assistanceRepo = PipAssistanceRepositoryImpl(
        remoteDatasource: remoteDatasource,
      );
      complaintRepo = PipComplaintRepositoryImpl(
        remoteDatasource: remoteDatasource,
      );
    });

    test('getAssistanceRecord returns eligible pendingStudentData with 5 required docs', () async {
      final res = await assistanceRepo.getAssistanceRecord();
      expect(res.isRight, isTrue);
      expect(res.right.eligibilityStatus, PipEligibilityStatus.eligible);
      expect(res.right.stage, PipStage.pendingStudentData);
      expect(res.right.requiredDocuments.length, 5);
      expect(remoteDatasource, isA<PipRemoteDatasource>());
    });

    test('submitStudentProfile transitions stage & maps ValidationException / 409 cleanly', () async {
      final profile = PipStudentProfile(
        studentName: 'Budi Santoso',
        nisn: '1234567890',
        nik: '3175010101010001',
        schoolName: 'SD Negeri 01 Jakarta',
        educationLevel: 'SD',
        gradeClass: '5',
        parentName: 'Ahmad Santoso',
        parentPhone: '081234567890',
        documents: {
          for (final d in PipDocumentType.values) d: '/tmp/${d.name}.jpg',
        },
        submittedAt: DateTime(2025, 5, 15),
      );

      remoteDatasource.nextSubmitError = const ValidationException(
        'Validasi gagal',
        errors: {
          'nisn': ['NISN sudah dipakai'],
        },
        statusCode: 422,
      );
      final failed = await assistanceRepo.submitStudentProfile(
        profile,
        isEdit: false,
      );
      expect(failed.isLeft, isTrue);
      expect(failed.left, isA<ValidationFailure>());
      expect(
        (failed.left as ValidationFailure).fieldErrors['nisn'],
        ['NISN sudah dipakai'],
      );

      final res = await assistanceRepo.submitStudentProfile(
        profile,
        isEdit: false,
      );
      expect(res.isRight, isTrue);
      expect(res.right.stage, PipStage.waitingDecree);
      expect(res.right.student?.studentName, 'Budi Santoso');
      expect(res.right.student?.uploadedCountFor(PipDocumentType.values), 5);
    });

    test('createComplaint, getComplaints page & getComplaintDetail work end-to-end', () async {
      final created = await complaintRepo.createComplaint(
        category: PipComplaintCategory.danaBelumCair,
        title: 'Dana belum masuk',
        description: 'SK sudah terbit namun dana belum masuk.',
        phoneNumber: '081234567890',
      );
      expect(created.isRight, isTrue);
      expect(created.right.ticketCode, '#PIP-2026-001');
      expect(created.right.status, PipComplaintStatus.terkirim);

      final listRes = await complaintRepo.getComplaints();
      expect(listRes.isRight, isTrue);
      expect(listRes.right.summary.total, 1);
      expect(listRes.right.summary.openCount, 1);
      expect(listRes.right.items.single.ticketCode, '#PIP-2026-001');

      final detailRes = await complaintRepo.getComplaintDetail(created.right.id);
      expect(detailRes.isRight, isTrue);
      expect(detailRes.right.id, created.right.id);
    });
  });
}
