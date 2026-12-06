import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_history_tab.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_status_tab.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_student_tab.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final sampleProfile = PipStudentProfile(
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

  group('PIP Detail Tabs (Status, History, Student)', () {
    testWidgets('PipStatusTab renders Stage 3 SK info and active timeline without 4-dokumen copy', (
      tester,
    ) async {
      final record = PipAssistanceRecord(
        stage: PipStage.waitingDisbursement,
        academicYear: '2025/2026',
        decreeNumber: 'SK-PIP-2025/041',
        decreeDateLabel: '15 Mei 2025',
        estimatedDisbursementLabel: 'Estimasi pencairan minggu ini.',
        student: sampleProfile,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: PipStatusTab(
              record: record,
              onContinueToForm: () {},
              onShowTerms: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(
        find.textContaining('SK-PIP-2025/041'),
        findsOneWidget,
      );
      expect(find.text('Dalam Proses'), findsOneWidget);
      expect(find.textContaining('4 dokumen'), findsNothing);
    });

    testWidgets('PipHistoryTab filters disbursements by academicYear', (
      tester,
    ) async {
      final record = PipAssistanceRecord(
        stage: PipStage.disbursed,
        academicYear: '2025/2026',
        student: sampleProfile,
        disbursements: const [
          PipDisbursementItem(
            id: '1',
            academicYear: '2025/2026',
            semesterLabel: 'Semester 1',
            dateLabel: '20 Agu 2025',
            status: PipDisbursementStatus.berhasil,
          ),
          PipDisbursementItem(
            id: '2',
            academicYear: '2024/2025',
            semesterLabel: 'Semester 2',
            dateLabel: '13 Jan 2025',
            status: PipDisbursementStatus.berhasil,
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: PipHistoryTab(
              record: record,
              onContinueToForm: () {},
              onViewStatus: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Semester 1 · 2025/2026'), findsOneWidget);
      expect(find.text('Semester 2 · 2024/2025'), findsOneWidget);

      await tester.tap(find.text('Semua Tahun Ajaran'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2025/2026').last);
      await tester.pumpAndSettle();

      expect(find.text('Semester 1 · 2025/2026'), findsOneWidget);
      expect(find.text('Semester 2 · 2024/2025'), findsNothing);
    });

    testWidgets('PipStudentTab shows 5/5 Lengkap with Foto Anak and hides edit button post-SK', (
      tester,
    ) async {
      final editableRecord = PipAssistanceRecord(
        stage: PipStage.waitingDecree,
        academicYear: '2025/2026',
        student: sampleProfile,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: PipStudentTab(
              record: editableRecord,
              onContinueToForm: () {},
              onEditStudent: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('5/5 Lengkap'), findsOneWidget);
      expect(find.text('Foto Anak / Siswa'), findsOneWidget);
      expect(find.text('Perbarui Data Siswa'), findsOneWidget);

      // Post-SK lock (Review Focus #3)
      final lockedRecord = editableRecord.copyWith(
        stage: PipStage.waitingDisbursement,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: PipStudentTab(
              record: lockedRecord,
              onContinueToForm: () {},
              onEditStudent: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Perbarui Data Siswa'), findsNothing);
    });
  });
}
