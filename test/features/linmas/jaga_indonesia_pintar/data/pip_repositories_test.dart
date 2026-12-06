import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_local_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_assistance_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_complaint_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PIP Data Layer (LocalDatasource & Repositories)', () {
    late PipLocalDatasourceImpl localDatasource;
    late PipAssistanceRepositoryImpl assistanceRepo;
    late PipComplaintRepositoryImpl complaintRepo;

    setUp(() {
      localDatasource = PipLocalDatasourceImpl();
      assistanceRepo = PipAssistanceRepositoryImpl(
        localDatasource: localDatasource,
      );
      complaintRepo = PipComplaintRepositoryImpl(
        localDatasource: localDatasource,
      );
    });

    test('getAssistanceRecord returns eligible pendingStudentData with 5 required docs', () async {
      final res = await assistanceRepo.getAssistanceRecord();
      expect(res.isRight, isTrue);
      expect(res.right.eligibilityStatus, PipEligibilityStatus.eligible);
      expect(res.right.stage, PipStage.pendingStudentData);
      expect(res.right.requiredDocuments.length, 5);
    });

    test('submitStudentProfile transitions stage to waitingDecree and persists 5 docs', () async {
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

      final res = await assistanceRepo.submitStudentProfile(
        profile,
        isEdit: false,
      );
      expect(res.isRight, isTrue);
      expect(res.right.stage, PipStage.waitingDecree);
      expect(res.right.student?.studentName, 'Budi Santoso');
      expect(res.right.student?.uploadedCountFor(PipDocumentType.values), 5);
    });

    test('createComplaint generates sequential #PIP-2025-NNN ticket and prepends to list', () async {
      final created = await complaintRepo.createComplaint(
        category: PipComplaintCategory.danaBelumCair,
        title: 'Dana belum masuk',
        description: 'SK sudah terbit namun dana belum masuk.',
        phoneNumber: '081234567890',
      );
      expect(created.isRight, isTrue);
      expect(created.right.ticketCode, '#PIP-2025-001');
      expect(created.right.status, PipComplaintStatus.terkirim);

      final listRes = await complaintRepo.getComplaints();
      expect(listRes.isRight, isTrue);
      expect(listRes.right.length, 1);
      expect(listRes.right.first.ticketCode, '#PIP-2025-001');
    });
  });
}
