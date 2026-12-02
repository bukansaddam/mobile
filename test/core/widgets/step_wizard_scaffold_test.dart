import 'dart:io';

import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/widgets/app_bar_circle_button.dart';
import 'package:akar/core/widgets/step_wizard_scaffold.dart';
import 'package:akar/features/auth/presentation/widgets/ektp_scan_step.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('StepWizardScaffold', () {
    testWidgets(
      'renders Step X of N, title, subtitle, notice banner, and action buttons',
      (tester) async {
        var primaryTapped = false;
        var secondaryTapped = false;
        var leadingTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: StepWizardScaffold(
              currentStep: 2,
              totalSteps: 6,
              title: 'Data Identitas',
              subtitle: 'Periksa kembali data diri Anda.',
              leading: AppBarCircleButton.back(
                onPressed: () => leadingTapped = true,
              ),
              trailing: TextButton(
                onPressed: () {},
                child: const Text('Bantuan'),
              ),
              noticeMessage: 'Mohon pastikan NIK sesuai e-KTP asli.',
              body: const SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text('Body Content'),
              ),
              secondaryLabel: 'Kembali',
              onSecondaryPressed: () => secondaryTapped = true,
              primaryLabel: 'Lanjut',
              onPrimaryPressed: () => primaryTapped = true,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Step 2 of 6'), findsOneWidget);
        expect(find.text('Data Identitas'), findsOneWidget);
        expect(find.text('Periksa kembali data diri Anda.'), findsOneWidget);
        expect(
          find.text('Mohon pastikan NIK sesuai e-KTP asli.'),
          findsOneWidget,
        );
        expect(find.text('Bantuan'), findsOneWidget);
        expect(find.text('Body Content'), findsOneWidget);
        expect(find.text('Kembali'), findsOneWidget);
        expect(find.text('Lanjut'), findsOneWidget);

        final progressBar = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(progressBar.minHeight, equals(4));
        expect(progressBar.value, closeTo(2 / 6, 0.01));

        await tester.tap(find.byType(AppBarCircleButton));
        await tester.tap(find.text('Kembali'));
        await tester.tap(find.text('Lanjut'));
        await tester.pump(const Duration(milliseconds: 50));

        expect(leadingTapped, isTrue);
        expect(secondaryTapped, isTrue);
        expect(primaryTapped, isTrue);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'shows loading spinner and disables primary & secondary buttons when isLoading is true',
      (tester) async {
        var primaryTapped = false;
        var secondaryTapped = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: StepWizardScaffold(
              currentStep: 2,
              totalSteps: 6,
              title: 'Kirim Data',
              subtitle: 'Menyimpan perubahan.',
              body: const SizedBox.shrink(),
              secondaryLabel: 'Kembali',
              onSecondaryPressed: () => secondaryTapped = true,
              primaryLabel: 'Simpan',
              onPrimaryPressed: () => primaryTapped = true,
              isLoading: true,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Simpan'), findsNothing);

        final primaryButton = tester.widget<ElevatedButton>(
          find.byType(ElevatedButton),
        );
        final secondaryButton = tester.widget<OutlinedButton>(
          find.byType(OutlinedButton),
        );
        expect(primaryButton.onPressed, isNull);
        expect(secondaryButton.onPressed, isNull);

        await tester.tap(find.byType(ElevatedButton));
        await tester.tap(find.byType(OutlinedButton));
        await tester.pump(const Duration(milliseconds: 100));

        expect(primaryTapped, isFalse);
        expect(secondaryTapped, isFalse);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders cleanly without overflow at 320x640 and 2x text scale in light and dark themes',
      (tester) async {
        addTearDown(() => tester.binding.setSurfaceSize(null));
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.binding.setSurfaceSize(const Size(320, 640));
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;

        for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: MediaQuery(
                data: const MediaQueryData(
                  size: Size(320, 640),
                  disableAnimations: true,
                ),
                child: StepWizardScaffold(
                  currentStep: 1,
                  totalSteps: 6,
                  title: 'Judul Langkah Panjang Untuk Layar Kecil',
                  subtitle: 'Subjudul informatif yang tetap terbaca rapi.',
                  noticeMessage: 'Catatan revisi penting untuk dilengkapi.',
                  body: const SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text('Isi Formulir'),
                  ),
                  secondaryLabel: 'Batal',
                  onSecondaryPressed: () {},
                  primaryLabel: 'Simpan & Lanjut',
                  onPrimaryPressed: () {},
                ),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 100));

          expect(find.text('Step 1 of 6'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });

  group('EktpPreviewCard', () {
    testWidgets(
      'renders inside SingleChildScrollView without unbounded height and shows e-KTP Tersimpan badge for existingPhotoUrl',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    EktpPreviewCard(
                      existingPhotoUrl: 'https://example.com/ktp.webp',
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('e-KTP Tersimpan'), findsOneWidget);
        expect(find.byType(AspectRatio), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'shows scanning overlay without throwing when isScanning is true inside SingleChildScrollView',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: EktpPreviewCard(
                  photo: File('nonexistent_ktp.jpg'),
                  isScanning: true,
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.text('Memindai data e-KTP...'), findsOneWidget);
        expect(find.text('e-KTP Tersimpan'), findsNothing);
        expect(find.byTooltip('Hapus foto'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
