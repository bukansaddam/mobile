import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/state_views.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('EmptyStateView & ErrorStateView', () {
    testWidgets(
      'EmptyStateView renders icon, title, message, 48dp primary CTA, and invokes callback',
      (tester) async {
        var tapped = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: EmptyStateView(
                icon: AkarIconName.recycle,
                title: 'Belum Ada Laporan Bank Sampah',
                message:
                    'Catat penimbangan sampah warga untuk memantau data setoran bank sampah.',
                actionTitle: 'Catat Setoran',
                actionIcon: AkarIconName.add,
                onAction: () => tapped++,
              ),
            ),
          ),
        );

        expect(find.text('Belum Ada Laporan Bank Sampah'), findsOneWidget);
        expect(find.text('Catat Setoran'), findsOneWidget);

        final buttonFinder = find.byType(ElevatedButton);
        expect(buttonFinder, findsOneWidget);
        final button = tester.widget<ElevatedButton>(buttonFinder);
        expect(
          button.style?.backgroundColor?.resolve({}),
          AppColorScheme.light.primary,
        );
        expect(tester.getSize(buttonFinder).height, greaterThanOrEqualTo(48));

        await tester.tap(buttonFinder);
        await tester.pump();
        expect(tapped, 1);
      },
    );

    testWidgets(
      'ErrorStateView renders retry button and hides button when onRetry is null',
      (tester) async {
        var retried = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: ErrorStateView(
                title: 'Gagal Memuat Laporan',
                message: 'Koneksi terputus.',
                onRetry: () => retried++,
              ),
            ),
          ),
        );

        expect(find.text('Gagal Memuat Laporan'), findsOneWidget);
        expect(find.text('Koneksi terputus.'), findsOneWidget);
        expect(find.text('Coba Lagi'), findsOneWidget);

        await tester.tap(find.text('Coba Lagi'));
        await tester.pump();
        expect(retried, 1);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: ErrorStateView(message: 'Koneksi terputus.'),
            ),
          ),
        );
        expect(find.byType(ElevatedButton), findsNothing);
      },
    );

    testWidgets(
      'supports non-scrollable SliverFillRemaining mode and 320x640 @ 1.3x in Light and Dark themes without overflow',
      (tester) async {
        addTearDown(() => tester.binding.setSurfaceSize(null));
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.binding.setSurfaceSize(const Size(320, 640));
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;

        for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyStateView(
                        scrollable: false,
                        icon: AkarIconName.searchOff,
                        title: 'Laporan Tidak Ditemukan',
                        message:
                            'Tidak ada laporan yang cocok dengan pencarian dan filter yang dipilih.',
                        actionTitle: 'Reset Pencarian & Filter',
                        actionIcon: AkarIconName.close,
                        onAction: () {},
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );

          await tester.pumpAndSettle();
          expect(find.text('Laporan Tidak Ditemukan'), findsOneWidget);
          expect(find.text('Reset Pencarian & Filter'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
