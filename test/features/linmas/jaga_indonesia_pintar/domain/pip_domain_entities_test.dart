import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_assistance_repository.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_complaint_repository.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/create_pip_complaint_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/submit_pip_student_profile_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubAssistanceRepo implements PipAssistanceRepository {
  PipAssistanceRecord record;
  int submitCalls = 0;

  _StubAssistanceRepo(this.record);

  @override
  Future<Either<Failure, PipAssistanceRecord>> getAssistanceRecord() async =>
      Right(record);

  @override
  Future<Either<Failure, PipAssistanceRecord>> submitStudentProfile(
    PipStudentProfile profile, {
    required bool isEdit,
    bool declarationAccepted = true,
  }) async {
    submitCalls++;
    record = record.copyWith(
      stage: record.stage == PipStage.pendingStudentData
          ? PipStage.waitingDecree
          : record.stage,
      student: profile,
    );
    return Right(record);
  }
}

class _StubComplaintRepo implements PipComplaintRepository {
  final List<PipComplaintTicket> tickets = [];

  @override
  Future<Either<Failure, PipComplaintPage>> getComplaints({
    PipComplaintStatus? status,
    PipComplaintCategory? category,
    String? search,
    int page = 1,
    int perPage = 20,
  }) async => Right(
    PipComplaintPage(
      summary: PipComplaintSummary(
        total: tickets.length,
        openCount: tickets.where((t) => t.status.isOpen).length,
        completedCount: tickets
            .where((t) => t.status == PipComplaintStatus.selesai)
            .length,
      ),
      items: List.unmodifiable(tickets),
      currentPage: page,
      lastPage: 1,
      perPage: perPage,
      total: tickets.length,
      hasMore: false,
    ),
  );

  @override
  Future<Either<Failure, PipComplaintTicket>> getComplaintDetail(
    String id,
  ) async => Right(tickets.firstWhere((t) => t.id == id || t.ticketCode == id));

  @override
  Future<Either<Failure, PipComplaintTicket>> createComplaint({
    required PipComplaintCategory category,
    required String title,
    required String description,
    required String phoneNumber,
    String? attachmentPath,
    String? studentSummary,
  }) async {
    final ticket = PipComplaintTicket(
      ticketCode: '#PIP-2025-001',
      category: category,
      title: title,
      description: description,
      phoneNumber: phoneNumber,
      status: PipComplaintStatus.terkirim,
      createdAtLabel: '18 Mei 2025 · 09:40 WIB',
      attachmentPath: attachmentPath,
      studentSummary: studentSummary,
      timeline: const [
        PipComplaintTimelineStep(
          title: 'Pengaduan Terkirim',
          subtitle: 'Tiket diterima sistem layanan PIP.',
          timeLabel: 'Baru saja',
          isCompleted: true,
        ),
      ],
    );
    tickets.insert(0, ticket);
    return Right(ticket);
  }
}

void main() {
  group('PIP Domain Entities & UseCases', () {
    test('PipDocumentType starts with fotoAnak and contains 5 default required documents', () {
      expect(PipDocumentType.values.length, 5);
      expect(PipDocumentType.values.first, PipDocumentType.fotoAnak);
      expect(PipDocumentType.fotoAnak.label, 'Foto Anak / Siswa');
      expect(PipDocumentType.fotoAnak.isPhotoDocument, isTrue);
    });

    test('hasAllDocuments evaluates dynamically against provided requiredDocuments list', () {
      final profile = PipStudentProfile(
        studentName: 'Budi Santoso',
        nisn: '1234567890',
        nik: '3175010101010001',
        schoolName: 'SD Negeri 01 Jakarta',
        educationLevel: 'SD',
        gradeClass: '5',
        parentName: 'Ahmad Santoso',
        parentPhone: '081234567890',
        documents: const {
          PipDocumentType.fotoAnak: '/tmp/foto.jpg',
          PipDocumentType.kartuKeluarga: '/tmp/kk.jpg',
        },
        submittedAt: DateTime(2025, 5, 10),
      );

      expect(profile.hasAllDocuments(PipDocumentType.values), isFalse);
      expect(
        profile.hasAllDocuments(const [
          PipDocumentType.fotoAnak,
          PipDocumentType.kartuKeluarga,
        ]),
        isTrue,
      );
      expect(profile.initials, 'BS');
    });

    test('SubmitPipStudentProfileUsecase rejects incomplete documents and post-SK edits', () async {
      final repo = _StubAssistanceRepo(
        const PipAssistanceRecord(
          eligibilityStatus: PipEligibilityStatus.eligible,
          stage: PipStage.pendingStudentData,
          academicYear: '2025/2026',
        ),
      );
      final usecase = SubmitPipStudentProfileUsecase(repo);

      final incomplete = PipStudentProfile(
        studentName: 'Budi Santoso',
        nisn: '1234567890',
        nik: '3175010101010001',
        schoolName: 'SD Negeri 01 Jakarta',
        educationLevel: 'SD',
        gradeClass: '5',
        parentName: 'Ahmad Santoso',
        parentPhone: '081234567890',
        documents: const {PipDocumentType.fotoAnak: '/tmp/foto.jpg'},
        submittedAt: DateTime(2025, 5, 10),
      );

      final resIncomplete = await usecase(incomplete, isEdit: false);
      expect(resIncomplete.isLeft, isTrue);
      expect(resIncomplete.left, isA<ValidationFailure>());
      expect(repo.submitCalls, 0);

      // Post-SK lock check (Review Focus #3)
      final lockedRepo = _StubAssistanceRepo(
        const PipAssistanceRecord(
          eligibilityStatus: PipEligibilityStatus.eligible,
          stage: PipStage.waitingDisbursement,
          academicYear: '2025/2026',
        ),
      );
      final lockedUsecase = SubmitPipStudentProfileUsecase(lockedRepo);
      final fullDocs = {
        for (final doc in PipDocumentType.values) doc: '/tmp/${doc.name}.jpg',
      };
      final complete = PipStudentProfile(
        studentName: 'Budi Santoso',
        nisn: '1234567890',
        nik: '3175010101010001',
        schoolName: 'SD Negeri 01 Jakarta',
        educationLevel: 'SD',
        gradeClass: '5',
        parentName: 'Ahmad Santoso',
        parentPhone: '081234567890',
        documents: fullDocs,
        submittedAt: DateTime(2025, 5, 10),
      );

      final resLocked = await lockedUsecase(
        complete,
        isEdit: true,
        canEditStudent: lockedRepo.record.canEditStudent,
      );
      expect(resLocked.isLeft, isTrue);
      expect(resLocked.left, isA<ValidationFailure>());
      expect(lockedRepo.submitCalls, 0);
    });

    test('CreatePipComplaintUsecase validates required fields and succeeds when valid', () async {
      final repo = _StubComplaintRepo();
      final usecase = CreatePipComplaintUsecase(repo);

      final invalid = await usecase(
        category: PipComplaintCategory.sanggahStatus,
        title: '  ',
        description: 'Detail kendala',
        phoneNumber: '081234567890',
      );
      expect(invalid.isLeft, isTrue);
      expect(invalid.left, isA<ValidationFailure>());

      final valid = await usecase(
        category: PipComplaintCategory.sanggahStatus,
        title: 'Sanggah status belum lolos',
        description: 'Anak terdaftar KK aktif dan sekolah negeri.',
        phoneNumber: '081234567890',
      );
      expect(valid.isRight, isTrue);
      expect(valid.right.ticketCode, '#PIP-2025-001');
    });
  });
}
