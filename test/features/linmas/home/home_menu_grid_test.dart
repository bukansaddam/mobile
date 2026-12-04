import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/linmas/home/presentation/widgets/all_services_sheet.dart';
import 'package:akar/features/linmas/home/presentation/widgets/home_menu_grid.dart';
import 'package:akar/features/linmas/home/presentation/widgets/home_menu_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  List<HomeMenuItem> buildTestItems(
    BuildContext context, {
    required List<String> tappedIds,
  }) {
    final colors = context.appColors;
    return [
      HomeMenuItem(
        id: 'perbarui_posisi',
        title: 'Perbarui Posisi',
        shortTitle: 'Perbarui Posisi',
        subtitle: 'Swafoto & Lokasi',
        assetPath: 'assets/menu_icons/menu_perbarui_posisi.webp',
        fallbackIcon: Icons.co_present_rounded,
        accentColor: colors.primary,
        group: HomeMenuGroup.dailyOperations,
        onTap: () => tappedIds.add('perbarui_posisi'),
      ),
      HomeMenuItem(
        id: 'laporan_harian',
        title: 'Laporan Harian',
        shortTitle: 'Laporan Harian',
        subtitle: 'Catatan & Kegiatan',
        assetPath: 'assets/menu_icons/menu_laporan_harian.webp',
        fallbackIcon: Icons.assignment_rounded,
        accentColor: colors.indigo,
        group: HomeMenuGroup.dailyOperations,
        onTap: () => tappedIds.add('laporan_harian'),
      ),
      HomeMenuItem(
        id: 'laporan_insidentil',
        title: 'Laporan Insidentil',
        shortTitle: 'Insidentil',
        subtitle: 'Kejadian Lapangan',
        assetPath: 'assets/menu_icons/menu_laporan_insidentil.webp',
        fallbackIcon: Icons.report_problem_rounded,
        accentColor: colors.error,
        group: HomeMenuGroup.dailyOperations,
        onTap: () => tappedIds.add('laporan_insidentil'),
      ),
      HomeMenuItem(
        id: 'demografi',
        title: 'Demografi',
        shortTitle: 'Demografi',
        subtitle: 'Tokoh Sekitar',
        assetPath: 'assets/menu_icons/menu_demografi.webp',
        fallbackIcon: Icons.badge_rounded,
        accentColor: colors.emerald,
        group: HomeMenuGroup.dailyOperations,
        onTap: () => tappedIds.add('demografi'),
      ),
      HomeMenuItem(
        id: 'bank_sampah',
        title: 'Bank Sampah',
        shortTitle: 'Bank Sampah',
        subtitle: 'Laporan & Setor',
        assetPath: 'assets/menu_icons/menu_bank_sampah.webp',
        fallbackIcon: Icons.recycling_rounded,
        accentColor: colors.info,
        group: HomeMenuGroup.dailyOperations,
        onTap: () => tappedIds.add('bank_sampah'),
      ),
      HomeMenuItem(
        id: 'pembayaran',
        title: 'Layanan Pembayaran',
        shortTitle: 'Pembayaran',
        subtitle: 'Tagihan & Transaksi',
        assetPath: 'assets/menu_icons/menu_pembayaran.webp',
        fallbackIcon: Icons.account_balance_wallet_rounded,
        accentColor: colors.primary,
        group: HomeMenuGroup.dailyOperations,
        onTap: () => tappedIds.add('pembayaran'),
      ),
      HomeMenuItem(
        id: 'jaga_tanah',
        title: 'Jaga Tanah',
        shortTitle: 'Jaga Tanah',
        subtitle: 'Aset Tanah',
        assetPath: 'assets/menu_icons/menu_jaga_tanah.webp',
        fallbackIcon: Icons.landscape_rounded,
        accentColor: colors.earth,
        group: HomeMenuGroup.programJaga,
        onTap: () => tappedIds.add('jaga_tanah'),
      ),
      HomeMenuItem(
        id: 'jaga_indonesia_pintar',
        title: 'Jaga Indonesia Pintar',
        shortTitle: 'Jaga Indo Pintar',
        subtitle: 'Laporan & PIP',
        assetPath: 'assets/menu_icons/menu_jaga_indonesia_pintar.webp',
        fallbackIcon: Icons.school_rounded,
        accentColor: colors.indigo,
        group: HomeMenuGroup.programJaga,
        onTap: () => tappedIds.add('jaga_indonesia_pintar'),
      ),
      HomeMenuItem(
        id: 'jaga_budidaya_ikan',
        title: 'Jaga Budidaya Ikan',
        shortTitle: 'Budidaya Ikan',
        subtitle: 'Panen & Kolam',
        assetPath: 'assets/menu_icons/menu_jaga_budidaya_ikan.webp',
        fallbackIcon: Icons.set_meal_rounded,
        accentColor: colors.info,
        group: HomeMenuGroup.programJaga,
        onTap: () => tappedIds.add('jaga_budidaya_ikan'),
      ),
      HomeMenuItem(
        id: 'jaga_incinerator',
        title: 'Jaga Incinerator',
        shortTitle: 'Incinerator',
        subtitle: 'Kondisi Unit',
        assetPath: 'assets/menu_icons/menu_jaga_incinerator.webp',
        fallbackIcon: Icons.local_fire_department_rounded,
        accentColor: colors.orange,
        group: HomeMenuGroup.programJaga,
        onTap: () => tappedIds.add('jaga_incinerator'),
      ),
      HomeMenuItem(
        id: 'jaga_tani',
        title: 'Jaga Tani',
        shortTitle: 'Jaga Tani',
        subtitle: 'Bantuan Pupuk',
        assetPath: 'assets/menu_icons/menu_jaga_tani.webp',
        fallbackIcon: Icons.agriculture_rounded,
        accentColor: colors.success,
        group: HomeMenuGroup.programJaga,
        onTap: () => tappedIds.add('jaga_tani'),
      ),
    ];
  }

  Widget buildHost({
    required ThemeMode themeMode,
    required Size size,
    required double textScale,
    required List<String> tappedIds,
  }) {
    return MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              final allItems = buildTestItems(context, tappedIds: tappedIds);
              final dailyItems = allItems
                  .where((e) => e.group == HomeMenuGroup.dailyOperations)
                  .toList();
              final jagaItems = allItems
                  .where((e) => e.group == HomeMenuGroup.programJaga)
                  .toList();
              final primaryItems = allItems.take(5).toList();

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: HomeMenuGrid(
                  primaryItems: primaryItems,
                  onMoreTap: () => AllServicesSheet.show(
                    context,
                    dailyItems: dailyItems,
                    jagaItems: jagaItems,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  group('HomeMenuGrid & AllServicesSheet', () {
    testWidgets(
      'renders 6 slots (3x2 with 4px spacing) without overflow in Light, Dark, and narrow 320x640 with 1.3x textScale',
      (tester) async {
        final tapped = <String>[];

        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          buildHost(
            themeMode: ThemeMode.light,
            size: const Size(320, 640),
            textScale: 1.3,
            tappedIds: tapped,
          ),
        );
        await tester.pumpAndSettle();

        final grid = tester.widget<GridView>(find.byType(GridView));
        final delegate =
            grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
        expect(delegate.crossAxisCount, 3);
        expect(delegate.crossAxisSpacing, 4);
        expect(delegate.mainAxisSpacing, 4);

        expect(find.text('Perbarui Posisi'), findsOneWidget);
        expect(find.text('Bank Sampah'), findsOneWidget);
        expect(find.text('Lainnya'), findsOneWidget);
        expect(find.text('Pembayaran'), findsNothing);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          buildHost(
            themeMode: ThemeMode.dark,
            size: const Size(320, 640),
            textScale: 1.3,
            tappedIds: tapped,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'tapping Lainnya opens AllServicesSheet with 2 groups and tapping a card closes sheet and triggers onTap',
      (tester) async {
        final tapped = <String>[];

        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          buildHost(
            themeMode: ThemeMode.light,
            size: const Size(390, 844),
            textScale: 1.0,
            tappedIds: tapped,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Lainnya'));
        await tester.pumpAndSettle();

        expect(find.text('Semua Layanan'), findsOneWidget);
        expect(find.text('Operasional Harian'), findsOneWidget);
        expect(find.text('Layanan Pembayaran'), findsOneWidget);
        expect(find.text('Program Jaga'), findsOneWidget);
        expect(find.text('Jaga Budidaya Ikan'), findsOneWidget);
        expect(find.text('Jaga Incinerator'), findsOneWidget);
        expect(find.text('Jaga Tani'), findsOneWidget);
        expect(find.text('Bantuan Pupuk'), findsOneWidget);

        await tester.ensureVisible(find.text('Jaga Tani'));
        await tester.tap(find.text('Jaga Tani'));
        await tester.pumpAndSettle();

        expect(find.text('Semua Layanan'), findsNothing);
        expect(tapped, ['jaga_tani']);
      },
    );
  });
}
