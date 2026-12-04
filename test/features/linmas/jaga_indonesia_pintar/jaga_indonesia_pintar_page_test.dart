import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/models/jaga_indonesia_pintar_models.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/jaga_indonesia_pintar_page.dart';
import 'package:akar/features/masyarakat/complaint/presentation/pages/location_picker_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const linmasUser = UserEntity(
    id: 1,
    name: 'Petugas Linmas',
    role: 'officer',
    needsDataUpdate: false,
    isDataUpdated: true,
    isInitialQuizCompleted: true,
  );

  const memberUser = UserEntity(
    id: 2,
    name: 'Warga',
    role: 'member',
    needsDataUpdate: false,
    isDataUpdated: true,
  );

  setUp(() {
    JagaIndonesiaPintarStore.instance.resetForTest();
  });

  Widget buildTestHost({
    ThemeMode mode = ThemeMode.light,
    Size size = const Size(390, 844),
  }) {
    return MediaQuery(
      data: MediaQueryData(size: size),
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: mode,
        home: JagaIndonesiaPintarPage(
          locationPickerOverride: (
            context, {
            initialAddress,
            initialPosition,
          }) async => const LocationPickerResult(
            address: 'Jl. Pendidikan No. 5, Bandung',
            position: LatLng(-6.9147, 107.6098),
          ),
          pickPhotoOverride: (context, source) async => '/tmp/jip_proof.jpg',
        ),
      ),
    );
  }

  group('Jaga Indonesia Pintar', () {
    test('AppRouter.resolveRedirect enforces Linmas role on /jaga-indonesia-pintar', () {
      expect(
        AppRouter.resolveRedirect(
          authState: const AuthAuthenticated(user: linmasUser, token: 't'),
          location: AppRouter.jagaIndonesiaPintarPath,
          hasAllPermissions: true,
          hasCompletedSurvey: true,
        ),
        isNull,
      );

      expect(
        AppRouter.resolveRedirect(
          authState: const AuthAuthenticated(user: memberUser, token: 't'),
          location: AppRouter.jagaIndonesiaPintarPath,
          hasAllPermissions: true,
          hasCompletedSurvey: true,
        ),
        AppRouter.masyarakatMainPath,
      );
    });

    testWidgets(
      'displays PIP Anak Petugas notice card and opens Syarat & Ketentuan sheet',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          buildTestHost(mode: ThemeMode.dark, size: const Size(320, 640)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Jaga Indonesia Pintar'), findsOneWidget);
        expect(find.text('Pemberitahuan PIP Anak Petugas'), findsOneWidget);
        expect(find.text('Pelaporan'), findsWidgets);
        expect(find.text('Apresiasi Sekolah'), findsWidgets);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Lihat Syarat & Ketentuan'));
        await tester.pumpAndSettle();

        expect(find.text('Syarat & Ketentuan PIP'), findsOneWidget);
        expect(find.textContaining('NISN'), findsOneWidget);
      },
    );

    testWidgets(
      'submits Pelaporan form with validation, adds ticket to list, and opens detail',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(buildTestHost());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Pelaporan').first);
        await tester.pumpAndSettle();

        expect(find.text('Buat Laporan Pendidikan'), findsOneWidget);

        // Submit empty -> validation error
        await tester.ensureVisible(find.text('Kirim Laporan'));
        await tester.tap(find.text('Kirim Laporan'));
        await tester.pumpAndSettle();
        expect(find.text('Nama sekolah wajib diisi'), findsOneWidget);

        // Fill form
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Contoh: SDN 01 Sukajadi'),
          'SMPN 12 Bandung',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Ringkasan singkat laporan'),
          'Pungutan Seragam Wajib',
        );
        await tester.enterText(
          find.widgetWithText(
            TextFormField,
            'Jelaskan kronologi kejadian secara jelas dan jujur',
          ),
          'Wali murid diminta membeli paket seragam di luar ketentuan resmi.',
        );

        await tester.ensureVisible(find.text('Pilih di Peta'));
        await tester.tap(find.text('Pilih di Peta'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Kirim Laporan'));
        await tester.tap(find.text('Kirim Laporan'));
        await tester.pumpAndSettle();

        expect(find.text('Pungutan Seragam Wajib'), findsOneWidget);
        await tester.tap(find.text('Pungutan Seragam Wajib'));
        await tester.pumpAndSettle();

        expect(find.text('SMPN 12 Bandung'), findsWidgets);
      },
    );

    testWidgets(
      'submits Apresiasi Sekolah form with star rating and adds item to history',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(buildTestHost());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Apresiasi Sekolah').first);
        await tester.pumpAndSettle();

        expect(find.text('Beri Apresiasi Sekolah'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Cari atau ketik nama sekolah'),
          'SMAN 3 Bandung',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Ketik alamat atau pilih di peta'),
          'Jl. Belitung No. 8, Bandung',
        );
        await tester.tap(find.byTooltip('Bintang 5'));
        await tester.enterText(
          find.widgetWithText(
            TextFormField,
            'Ceritakan pelayanan terbaik yang diberikan sekolah',
          ),
          'Penyaluran informasi PIP sangat transparan dan ramah.',
        );

        await tester.ensureVisible(find.text('Kirim Apresiasi'));
        await tester.tap(find.text('Kirim Apresiasi'));
        await tester.pumpAndSettle();

        expect(find.text('SMAN 3 Bandung'), findsOneWidget);
        expect(find.text('Menunggu Moderasi'), findsOneWidget);
      },
    );
  });
}
