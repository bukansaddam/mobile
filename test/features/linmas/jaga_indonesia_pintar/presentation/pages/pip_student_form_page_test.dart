import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_assistance_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_assistance_record_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/submit_pip_student_profile_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_assistance_bloc/pip_assistance_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/pip_student_form_page.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_assistance_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_complaint_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Stub422Remote implements PipRemoteDatasource {
  @override
  Future<PipAssistanceModel> getAssistanceRecord() async =>
      const PipAssistanceModel(
        eligibilityStatus: PipEligibilityStatus.eligible,
        stage: PipStage.waitingDecree,
        canEditStudent: true,
        academicYear: '2025/2026',
        semesterAmountRupiah: 450000,
        requiredDocuments: PipDocumentType.values,
        estimatedDisbursementLabel: 'Rp 450.000 per semester',
        disbursements: [],
      );

  @override
  Future<PipAssistanceModel> submitStudentProfile(
    PipStudentProfile profile, {
    required bool isEdit,
    bool declarationAccepted = true,
  }) async {
    throw const ValidationException(
      'Validasi data siswa gagal.',
      errors: {
        'nisn': ['NISN sudah terdaftar di periode ini.'],
      },
      statusCode: 422,
    );
  }

  @override
  Future<PipComplaintPageModel> getComplaints({
    PipComplaintStatus? status,
    PipComplaintCategory? category,
    String? search,
    int page = 1,
    int perPage = 20,
  }) => throw UnimplementedError();

  @override
  Future<PipComplaintTicketModel> getComplaintDetail(String id) =>
      throw UnimplementedError();

  @override
  Future<PipComplaintTicketModel> createComplaint({
    required PipComplaintCategory category,
    required String title,
    required String description,
    required String phoneNumber,
    String? attachmentPath,
    String? studentSummary,
  }) => throw UnimplementedError();

  @override
  void cancelPending() {}
}

void main() {
  group('PipStudentFormPage (3 Steps, Jenjang Dropdown, 5 Docs & Confirmation)', () {
    testWidgets(
      'uses Dropdown for Jenjang Pendidikan (no ChoiceChip), blocks incomplete docs, preserves docs on Ubah, and uses confirmation dialog',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        PipStudentProfile? submittedProfile;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: PipStudentFormPage(
              defaultParentName: 'Ahmad Santoso',
              defaultParentPhone: '081234567890',
              pickDocumentOverride: (context, docType, source) async =>
                  '/tmp/${docType.name}.jpg',
              onSubmit: (profile, isEdit) async {
                submittedProfile = profile;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Dropdown instead of ChoiceChip
        expect(find.byType(ChoiceChip), findsNothing);
        expect(
          find.byKey(const ValueKey('pip_education_level_dropdown')),
          findsOneWidget,
        );

        // Change Jenjang SD -> SMP updates Kelas to Kelas 7
        final levelDd = find.byKey(
          const ValueKey('pip_education_level_dropdown'),
        );
        await tester.ensureVisible(levelDd);
        await tester.tap(levelDd);
        await tester.pumpAndSettle();
        await tester.tap(
          find.text('SMP (Sekolah Menengah Pertama)').last,
        );
        await tester.pumpAndSettle();
        expect(find.text('Kelas 7'), findsOneWidget);

        // Fill Step 1 required inputs
        await tester.enterText(
          find.widgetWithText(
            TextFormField,
            'Sesuai Kartu Keluarga atau ijazah',
          ),
          'Budi Santoso',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Masukkan 10 digit nomor NISN'),
          '1234567890',
        );
        await tester.enterText(
          find.widgetWithText(
            TextFormField,
            'Masukkan 16 digit NIK siswa pada KK',
          ),
          '3175010101010001',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Masukkan nama lengkap sekolah'),
          'SMP Negeri 01 Jakarta',
        );

        await tester.tap(find.text('Lanjut ke Dokumen'));
        await tester.pumpAndSettle();

        // Step 1 pill is now completed -> checkmark only (no number '1')
        expect(find.text('1'), findsNothing);
        expect(find.text('Foto Anak / Siswa *'), findsOneWidget);

        // Try advancing with 0 docs -> blocked with validation error
        await tester.tap(find.text('Lanjut ke Review'));
        await tester.pumpAndSettle();
        expect(
          find.text('Foto Anak / Siswa wajib dilampirkan.'),
          findsOneWidget,
        );
        expect(find.text('Review Data Anak PIP'), findsNothing);

        // Attach all 5 docs
        for (int i = 0; i < 5; i++) {
          final attach = find.text('Lampirkan Foto').first;
          await tester.ensureVisible(attach);
          await tester.tap(attach);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Galeri'));
          await tester.pumpAndSettle();
        }

        await tester.tap(find.text('Lanjut ke Review'));
        await tester.pumpAndSettle();

        // Completed pills 1 & 2 have no numbers '1' or '2'
        expect(find.text('1'), findsNothing);
        expect(find.text('2'), findsNothing);
        expect(find.text('Review Data Anak PIP'), findsOneWidget);
        expect(
          find.text('SMP (Sekolah Menengah Pertama) · Kelas 7'),
          findsOneWidget,
        );

        // Tap 'Ubah' on Section 1 -> jumps to Step 0 preserving filled fields & docs
        await tester.tap(find.text('Ubah').first);
        await tester.pumpAndSettle();
        expect(find.text('Budi Santoso'), findsOneWidget);

        // Go back to Step 2 -> docs still 5/5 -> Step 3 -> confirm submit
        await tester.tap(find.text('Lanjut ke Dokumen'));
        await tester.pumpAndSettle();
        expect(find.text('5/5'), findsOneWidget);

        await tester.tap(find.text('Lanjut ke Review'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Kirim Data Siswa'));
        await tester.pumpAndSettle();
        expect(find.text('Kirim Data Siswa?'), findsOneWidget);
        expect(
          find.text('SMP Negeri 01 Jakarta · 5/5 Dokumen Lengkap'),
          findsOneWidget,
        );

        await tester.tap(find.text('Ya, Kirim'));
        await tester.pumpAndSettle();

        expect(submittedProfile, isNotNull);
        expect(submittedProfile!.educationLevel, 'SMP');
        expect(submittedProfile!.gradeClass, '7');
        expect(submittedProfile!.documents.length, 5);
      },
    );

    testWidgets(
      '422 field error keeps form open, jumps back to Step 0, and displays server error on NISN',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final repo = PipAssistanceRepositoryImpl(
          remoteDatasource: _Stub422Remote(),
        );
        final bloc = PipAssistanceBloc(
          getRecord: GetPipAssistanceRecordUsecase(repo),
          submitProfile: SubmitPipStudentProfileUsecase(repo),
        )..add(const LoadPipAssistanceEvent());
        addTearDown(bloc.close);

        final initialProfile = PipStudentProfile(
          studentName: 'Raka Pratama',
          nisn: '0123456789',
          nik: '3204051208140002',
          schoolName: 'SDN 01',
          educationLevel: 'SD',
          gradeClass: '5',
          parentName: 'Agus Sunandar',
          parentPhone: '081234567890',
          documents: {
            for (final d in PipDocumentType.values) d: '/tmp/${d.apiKey}.webp',
          },
          submittedAt: DateTime(2026, 12, 7),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: BlocProvider<PipAssistanceBloc>.value(
              value: bloc,
              child: PipStudentFormPage(initialProfile: initialProfile),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Advance Step 0 -> Step 1 -> Step 2 -> Submit
        await tester.tap(find.text('Lanjut ke Dokumen'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lanjut ke Review'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Simpan Perubahan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ya, Simpan'));
        await tester.pumpAndSettle();

        // Form stays open, jumped to Step 0, showing inline server error on NISN
        expect(find.byType(PipStudentFormPage), findsOneWidget);
        expect(find.text('NISN sudah terdaftar di periode ini.'), findsOneWidget);
      },
    );
  });
}
