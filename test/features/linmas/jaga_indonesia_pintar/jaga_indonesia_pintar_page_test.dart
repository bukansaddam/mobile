import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/models/jaga_indonesia_pintar_models.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/jaga_indonesia_pintar_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _FakeAuthBloc(super.initialState);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() {
    PipAssistanceStore.instance.resetForTest();
  });

  Widget buildTestHost({
    ThemeMode themeMode = ThemeMode.light,
    Size size = const Size(390, 844),
    double textScale = 1.0,
    AuthBloc? authBloc,
  }) {
    final page = JagaIndonesiaPintarPage(
      pickDocumentOverride: (context, docType, source) async =>
          '/tmp/${docType.name}.jpg',
    );
    final child = authBloc != null
        ? BlocProvider<AuthBloc>.value(value: authBloc, child: page)
        : page;

    return MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: child,
      ),
    );
  }

  group('JagaIndonesiaPintarPage (PIP Anak Petugas)', () {
    testWidgets(
      'renders banner, status card, and 3 feature cards without TabBar in Light/Dark 320x640 1.3x',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          buildTestHost(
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
        expect(find.textContaining('Rp 450.000'), findsWidgets);
        expect(find.text('Contoh'), findsNothing);
        expect(find.textContaining('NPSN'), findsNothing);
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(find.text('Syarat & Ketentuan PIP'));
        await tester.tap(find.text('Syarat & Ketentuan PIP'));
        await tester.pumpAndSettle();

        expect(find.text('Informasi PIP'), findsOneWidget);
        expect(find.text('Mengerti'), findsOneWidget);

        await tester.ensureVisible(find.text('Mengerti'));
        await tester.tap(find.text('Mengerti'));
        await tester.pumpAndSettle();

        await tester.pumpWidget(
          buildTestHost(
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
      'banner Lanjutkan opens 2-step wizard without NPSN, requires 4 docs, updates status card, and populates Data Siswa & Cek Status subpages',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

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

        await tester.pumpWidget(buildTestHost(authBloc: authBloc));
        await tester.pumpAndSettle();

        // Tap Lanjutkan on eligibility banner -> opens 2-step wizard
        await tester.tap(find.text('Lanjutkan'));
        await tester.pumpAndSettle();

        expect(find.text('Lengkapi Data Anak PIP'), findsOneWidget);
        expect(find.textContaining('NPSN'), findsNothing);
        expect(find.text('Ahmad Santoso'), findsOneWidget);
        expect(find.text('081234567890'), findsOneWidget);

        // Validate empty Step 1
        await tester.tap(find.text('Lanjut ke Dokumen'));
        await tester.pumpAndSettle();
        expect(find.text('Nama siswa wajib diisi'), findsOneWidget);
        expect(find.text('NISN wajib diisi'), findsOneWidget);
        expect(find.text('NIK siswa wajib diisi'), findsOneWidget);

        // Fill Step 1 validly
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

        expect(find.text('Dokumen Wajib (0/4 terunggah)'), findsOneWidget);

        // Block submit before all 4 documents are uploaded
        await tester.tap(find.text('Kirim Data Siswa'));
        await tester.pumpAndSettle();
        expect(
          find.text('Kartu Keluarga (KK) wajib dilampirkan.'),
          findsOneWidget,
        );

        // Upload all 4 mandatory documents
        for (int i = 0; i < PipDocumentType.values.length; i++) {
          final attachBtn = find.text('Lampirkan Foto').first;
          await tester.ensureVisible(attachBtn);
          await tester.tap(attachBtn);
          await tester.pumpAndSettle();

          await tester.tap(find.text('Kamera'));
          await tester.pumpAndSettle();
        }

        expect(find.text('Dokumen Wajib (4/4 terunggah)'), findsOneWidget);

        await tester.tap(find.text('Kirim Data Siswa'));
        await tester.pumpAndSettle();

        // Back on hub: status card & banner updated
        expect(PipAssistanceStore.instance.value.stage, PipStage.waitingDecree);
        expect(find.text('Menunggu Surat Keputusan'), findsOneWidget);
        expect(find.text('Selengkapnya'), findsOneWidget);

        // Open Cek Status Penyaluran subpage
        await tester.tap(find.text('Cek Status\nPenyaluran'));
        await tester.pumpAndSettle();

        expect(find.text('Budi Santoso'), findsOneWidget);
        expect(find.text('Valid'), findsOneWidget);
        expect(find.text('Menunggu SK'), findsWidgets);

        // Return to hub and open Data Siswa subpage
        await tester.tap(find.byTooltip('Kembali'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Data\nSiswa'));
        await tester.pumpAndSettle();

        expect(find.text('SD Negeri 01 Jakarta'), findsOneWidget);
        expect(find.text('NISN: 1234567890'), findsOneWidget);
        expect(find.text('NIK: 3175010101010001'), findsOneWidget);
        expect(find.text('Ahmad Santoso'), findsOneWidget);
        expect(find.text('4/4 Lengkap'), findsOneWidget);
        expect(find.textContaining('NPSN'), findsNothing);
      },
    );

    testWidgets(
      'displays SK date, Rp 450.000 disbursement progress, and academic year filter via feature cards',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        PipAssistanceStore.instance.setRecordForTest(
          PipAssistanceRecord(
            stage: PipStage.waitingDisbursement,
            academicYear: '2025/2026',
            decreeNumber: 'SK-PIP-2025/041',
            decreeDateLabel: '15 Mei 2025',
            estimatedDisbursementLabel: 'Estimasi pencairan minggu ini.',
            student: PipStudentProfile(
              studentName: 'Budi Santoso',
              nisn: '1234567890',
              nik: '3175010101010001',
              schoolName: 'SD Negeri 01 Jakarta',
              educationLevel: 'SD',
              gradeClass: '5',
              parentName: 'Ahmad Santoso',
              parentPhone: '081234567890',
              documents: const {
                PipDocumentType.kartuKeluarga: '/tmp/kk.jpg',
                PipDocumentType.kartuPelajar: '/tmp/kp.jpg',
                PipDocumentType.sktm: '/tmp/sktm.jpg',
                PipDocumentType.suratPernyataanSekolah: '/tmp/sp.jpg',
              },
              submittedAt: DateTime(2025, 5, 1),
            ),
            disbursements: const [
              PipDisbursementItem(
                id: 'd1',
                academicYear: '2025/2026',
                semesterLabel: 'Semester 1',
                dateLabel: '20 Agu 2025',
                status: PipDisbursementStatus.berhasil,
              ),
              PipDisbursementItem(
                id: 'd2',
                academicYear: '2024/2025',
                semesterLabel: 'Semester 2',
                dateLabel: '13 Jan 2025',
                status: PipDisbursementStatus.berhasil,
              ),
            ],
          ),
        );

        await tester.pumpWidget(buildTestHost());
        await tester.pumpAndSettle();

        expect(find.text('Penyaluran Dalam Proses'), findsOneWidget);

        // Tap Status summary card -> opens Cek Status Penyaluran
        await tester.tap(find.text('Status Penyaluran PIP'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Surat Keputusan: 15 Mei 2025'),
          findsOneWidget,
        );
        expect(find.text('Dalam Proses'), findsOneWidget);

        await tester.tap(find.byTooltip('Kembali'));
        await tester.pumpAndSettle();

        // Tap Riwayat Penyaluran card -> opens Riwayat Penyaluran subpage
        await tester.tap(find.text('Riwayat\nPenyaluran'));
        await tester.pumpAndSettle();

        expect(find.text('Semester 1 · 2025/2026'), findsOneWidget);
        expect(find.text('Semester 2 · 2024/2025'), findsOneWidget);
        expect(find.text('Rp 450.000'), findsNWidgets(2));

        // Filter to 2025/2026
        await tester.tap(find.text('Semua Tahun Ajaran'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('2025/2026').last);
        await tester.pumpAndSettle();

        expect(find.text('Semester 1 · 2025/2026'), findsOneWidget);
        expect(find.text('Semester 2 · 2024/2025'), findsNothing);
      },
    );
  });
}
