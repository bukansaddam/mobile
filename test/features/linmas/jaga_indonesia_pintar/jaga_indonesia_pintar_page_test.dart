import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_assistance_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_complaint_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/create_pip_complaint_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_assistance_record_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_complaint_detail_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_complaints_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/submit_pip_student_profile_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_assistance_bloc/pip_assistance_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_complaint_bloc/pip_complaint_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/jaga_indonesia_pintar_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fake_pip_remote_datasource.dart';

class _FakeAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _FakeAuthBloc(super.initialState);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  ({
    FakePipRemoteDatasource remoteDatasource,
    PipAssistanceBloc assistanceBloc,
    PipComplaintBloc complaintBloc,
  })
  createDeps() {
    final remoteDatasource = FakePipRemoteDatasource();
    final assistanceRepo = PipAssistanceRepositoryImpl(
      remoteDatasource: remoteDatasource,
    );
    final complaintRepo = PipComplaintRepositoryImpl(
      remoteDatasource: remoteDatasource,
    );
    final assistanceBloc = PipAssistanceBloc(
      getRecord: GetPipAssistanceRecordUsecase(assistanceRepo),
      submitProfile: SubmitPipStudentProfileUsecase(assistanceRepo),
    );
    final complaintBloc = PipComplaintBloc(
      getComplaints: GetPipComplaintsUsecase(complaintRepo),
      getComplaintDetail: GetPipComplaintDetailUsecase(complaintRepo),
      createComplaint: CreatePipComplaintUsecase(complaintRepo),
    );
    addTearDown(() async {
      await assistanceBloc.close();
      await complaintBloc.close();
    });
    return (
      remoteDatasource: remoteDatasource,
      assistanceBloc: assistanceBloc,
      complaintBloc: complaintBloc,
    );
  }

  Widget buildTestHost({
    required PipAssistanceBloc assistanceBloc,
    required PipComplaintBloc complaintBloc,
    ThemeMode themeMode = ThemeMode.light,
    Size size = const Size(390, 844),
    double textScale = 1.0,
    AuthBloc? authBloc,
  }) {
    final page = JagaIndonesiaPintarPage(
      assistanceBloc: assistanceBloc,
      complaintBloc: complaintBloc,
      pickDocumentOverride: (context, docType, source) async =>
          '/tmp/${docType.name}.jpg',
      pickComplaintPhotoOverride: (context, source) async =>
          '/tmp/bukti_pip.jpg',
    );
    final child = authBloc != null
        ? BlocProvider<AuthBloc>.value(value: authBloc, child: page)
        : page;

    return MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      builder: (context, widget) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: widget!,
      ),
      home: child,
    );
  }

  group('JagaIndonesiaPintarPage (Hub 3 State & 01C Menu Cards)', () {
    testWidgets(
      'eligible state renders banner, status card, 3 clean cards, Pengaduan & S&K in Light/Dark 320x640 1.3x without AKAR/NPSN/4-dokumen',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final deps = createDeps();

        deps.remoteDatasource.setComplaints(const [
          PipComplaintTicket(
            ticketCode: '#PIP-2025-014',
            category: PipComplaintCategory.danaBelumCair,
            title: 'Dana belum masuk',
            description: 'Mohon verifikasi jadwal pencairan.',
            phoneNumber: '081234567890',
            status: PipComplaintStatus.diproses,
            createdAtLabel: '18 Mei 2025',
            timeline: [],
          ),
        ]);

        await tester.pumpWidget(
          buildTestHost(
            assistanceBloc: deps.assistanceBloc,
            complaintBloc: deps.complaintBloc,
            themeMode: ThemeMode.light,
            size: const Size(320, 640),
            textScale: 1.3,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(TabBar), findsNothing);
        expect(find.text('Jaga Indonesia Pintar'), findsOneWidget);
        expect(find.text('Selamat! Anda Lolos\nBantuan PIP Anak'), findsOneWidget);
        expect(find.text('Lanjutkan'), findsOneWidget);
        expect(find.text('Status Penyaluran PIP'), findsOneWidget);
        expect(find.text('Perlu Lengkapi Data'), findsOneWidget);
        expect(find.text('Cek Status\nPenyaluran'), findsOneWidget);
        expect(find.text('Riwayat\nPenyaluran'), findsOneWidget);
        expect(find.text('Data\nSiswa'), findsOneWidget);
        expect(find.text('1/4 tahap'), findsOneWidget);
        expect(find.text('0/5 dok'), findsOneWidget);
        expect(find.text('Pengaduan & Bantuan PIP'), findsOneWidget);
        expect(find.text('1 Diproses'), findsOneWidget);
        expect(find.text('Syarat & Ketentuan PIP'), findsOneWidget);
        expect(find.textContaining('AKAR'), findsNothing);
        expect(find.textContaining('NPSN'), findsNothing);
        expect(find.textContaining('4 dokumen'), findsNothing);
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(find.text('Syarat & Ketentuan PIP'));
        await tester.tap(find.text('Syarat & Ketentuan PIP'));
        await tester.pumpAndSettle();

        expect(find.text('Informasi PIP'), findsOneWidget);
        expect(find.textContaining('Foto Anak / Siswa'), findsOneWidget);
        expect(find.textContaining('AKAR'), findsNothing);
        expect(find.text('Mengerti'), findsOneWidget);

        await tester.ensureVisible(find.text('Mengerti'));
        await tester.tap(find.text('Mengerti'));
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          buildTestHost(
            assistanceBloc: deps.assistanceBloc,
            complaintBloc: deps.complaintBloc,
            themeMode: ThemeMode.dark,
            size: const Size(320, 640),
            textScale: 1.3,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'non-eligible states (notStarted & notEligible) hide 3 recipient cards while keeping Pengaduan & S&K visible',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final deps = createDeps();

        // 1. Belum Mulai Seleksi
        deps.remoteDatasource.setRecord(
          const PipAssistanceRecord(
            eligibilityStatus: PipEligibilityStatus.notStarted,
            stage: PipStage.pendingStudentData,
            academicYear: '2025/2026',
          ),
        );
        await tester.pumpWidget(
          buildTestHost(
            assistanceBloc: deps.assistanceBloc,
            complaintBloc: deps.complaintBloc,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Seleksi Bantuan PIP\nBelum Dimulai'), findsOneWidget);
        expect(find.text('Cek Status\nPenyaluran'), findsNothing);
        expect(find.text('Riwayat\nPenyaluran'), findsNothing);
        expect(find.text('Data\nSiswa'), findsNothing);
        expect(find.text('Pengaduan & Bantuan PIP'), findsOneWidget);
        expect(find.text('Syarat & Ketentuan PIP'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // 2. Tidak Mendapatkan PIP
        deps.remoteDatasource.setRecord(
          const PipAssistanceRecord(
            eligibilityStatus: PipEligibilityStatus.notEligible,
            stage: PipStage.pendingStudentData,
            academicYear: '2025/2026',
          ),
        );
        deps.assistanceBloc.add(const RefreshPipAssistanceEvent());
        await tester.pumpAndSettle();

        expect(find.text('Belum Terdaftar\nPenerima PIP'), findsOneWidget);
        expect(find.text('Cek Status\nPenyaluran'), findsNothing);
        expect(find.text('Pengaduan & Bantuan PIP'), findsOneWidget);
        expect(
          find.text('Ajukan sanggah status atau tanya kendala PIP'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        // 3. Pendaftaran Dibuka (started) -> tampil 3 kartu menu & CTA Daftar Sekarang
        deps.remoteDatasource.setRecord(
          const PipAssistanceRecord(
            eligibilityStatus: PipEligibilityStatus.started,
            stage: PipStage.pendingStudentData,
            academicYear: '2025/2026',
          ),
        );
        deps.assistanceBloc.add(const RefreshPipAssistanceEvent());
        await tester.pumpAndSettle();

        expect(find.text('Pendaftaran PIP\nSudah Dibuka'), findsOneWidget);
        expect(find.text('Daftar Sekarang'), findsOneWidget);
        expect(find.text('Pendaftaran PIP Dibuka'), findsOneWidget);
        expect(find.text('Cek Status\nPenyaluran'), findsOneWidget);
        expect(find.text('Riwayat\nPenyaluran'), findsOneWidget);
        expect(find.text('Data\nSiswa'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'full end-to-end Hub -> 3-step Form (5 docs) -> Confirmation Dialog -> updates Hub to Menunggu SK & 5/5 dok',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final deps = createDeps();

        final authBloc = _FakeAuthBloc(
          const AuthAuthenticated(
            user: UserEntity(
              id: 7,
              name: 'Ahmad Santoso',
              phoneNumber: '081234567890',
              role: 'linmas',
            ),
            token: 'token',
          ),
        );
        addTearDown(authBloc.close);

        await tester.pumpWidget(
          buildTestHost(
            assistanceBloc: deps.assistanceBloc,
            complaintBloc: deps.complaintBloc,
            authBloc: authBloc,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Lanjutkan'));
        await tester.pumpAndSettle();

        // Step 1: fill student & school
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
          'SD Negeri 01 Jakarta',
        );

        await tester.tap(find.text('Lanjut ke Dokumen'));
        await tester.pumpAndSettle();

        // Step 2: attach all 5 documents (including Foto Anak / Siswa)
        for (int i = 0; i < PipDocumentType.values.length; i++) {
          final attachBtn = find.text('Lampirkan Foto').first;
          await tester.ensureVisible(attachBtn);
          await tester.tap(attachBtn);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Kamera'));
          await tester.pumpAndSettle();
        }
        expect(find.text('5/5'), findsOneWidget);

        await tester.tap(find.text('Lanjut ke Review'));
        await tester.pumpAndSettle();

        // Step 3: Review
        expect(find.text('Review Data Anak PIP'), findsOneWidget);
        expect(find.text('3. Dokumen Wajib (5/5 Lengkap)'), findsOneWidget);

        await tester.tap(find.text('Kirim Data Siswa'));
        await tester.pumpAndSettle();

        // Confirmation dialog -> cancel first, verify not submitted
        expect(find.text('Kirim Data Siswa?'), findsOneWidget);
        await tester.tap(find.text('Periksa Lagi'));
        await tester.pumpAndSettle();
        expect(find.text('Review Data Anak PIP'), findsOneWidget);

        // Confirm submit
        await tester.tap(find.text('Kirim Data Siswa'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ya, Kirim'));
        await tester.pumpAndSettle();

        expect(find.text('Menunggu Surat Keputusan'), findsOneWidget);
        expect(find.text('2/4 tahap'), findsOneWidget);
        expect(find.text('5/5 dok'), findsOneWidget);
      },
    );
  });
}
