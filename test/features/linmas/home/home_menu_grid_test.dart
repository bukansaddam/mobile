import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/widgets/akar_menu_card.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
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
        subtitle: 'Swafoto & GPS',
        svgIcon: AkarIconName.perbaruiPosisi,
        accentColor: colors.primary,
        group: HomeMenuGroup.dailyOperations,
        onTap: () => tappedIds.add('perbarui_posisi'),
      ),
      HomeMenuItem(
        id: 'laporan_harian',
        title: 'Laporan Harian',
        shortTitle: 'Laporan Harian',
        subtitle: 'Kegiatan rutin',
        svgIcon: AkarIconName.laporanHarian,
        accentColor: colors.indigo,
        group: HomeMenuGroup.dailyOperations,
        onTap: () => tappedIds.add('laporan_harian'),
      ),
      HomeMenuItem(
        id: 'laporan_insidentil',
        title: 'Laporan Insidentil',
        shortTitle: 'Laporan Insidentil',
        subtitle: 'Kejadian',
        svgIcon: AkarIconName.laporanInsidentil,
        accentColor: colors.error,
        group: HomeMenuGroup.dailyOperations,
        onTap: () => tappedIds.add('laporan_insidentil'),
      ),
      HomeMenuItem(
        id: 'demografi',
        title: 'Demografi',
        shortTitle: 'Demografi',
        subtitle: 'Tokoh sekitar',
        svgIcon: AkarIconName.demografi,
        accentColor: colors.emerald,
        group: HomeMenuGroup.dailyOperations,
        onTap: () => tappedIds.add('demografi'),
      ),
      HomeMenuItem(
        id: 'bank_sampah',
        title: 'Bank Sampah',
        shortTitle: 'Bank Sampah',
        subtitle: 'Setor & lapor',
        svgIcon: AkarIconName.bankSampah,
        accentColor: colors.info,
        group: HomeMenuGroup.dailyOperations,
        onTap: () => tappedIds.add('bank_sampah'),
      ),
      HomeMenuItem(
        id: 'pembayaran',
        title: 'Layanan Pembayaran',
        shortTitle: 'Pembayaran',
        subtitle: 'Tagihan & Transaksi',
        svgIcon: AkarIconName.pembayaran,
        accentColor: colors.primary,
        group: HomeMenuGroup.dailyOperations,
        onTap: () => tappedIds.add('pembayaran'),
      ),
      HomeMenuItem(
        id: 'jaga_tanah',
        title: 'Jaga Tanah',
        shortTitle: 'Jaga Tanah',
        subtitle: 'Aset Tanah',
        svgIcon: AkarIconName.jagaTanah,
        accentColor: colors.earth,
        group: HomeMenuGroup.programJaga,
        onTap: () => tappedIds.add('jaga_tanah'),
      ),
      HomeMenuItem(
        id: 'jaga_indonesia_pintar',
        title: 'Jaga Indonesia Pintar',
        shortTitle: 'Jaga Indo Pintar',
        subtitle: 'Bantuan PIP Anak',
        svgIcon: AkarIconName.jagaIndonesiaPintar,
        accentColor: colors.indigo,
        group: HomeMenuGroup.programJaga,
        onTap: () => tappedIds.add('jaga_indonesia_pintar'),
      ),
      HomeMenuItem(
        id: 'jaga_budidaya_ikan',
        title: 'Jaga Budidaya Ikan',
        shortTitle: 'Budidaya Ikan',
        subtitle: 'Panen & Kolam',
        svgIcon: AkarIconName.jagaBudidayaIkan,
        accentColor: colors.info,
        group: HomeMenuGroup.programJaga,
        onTap: () => tappedIds.add('jaga_budidaya_ikan'),
      ),
      HomeMenuItem(
        id: 'jaga_incinerator',
        title: 'Jaga Incinerator',
        shortTitle: 'Incinerator',
        subtitle: 'Kondisi Unit',
        svgIcon: AkarIconName.jagaIncinerator,
        accentColor: colors.orange,
        group: HomeMenuGroup.programJaga,
        onTap: () => tappedIds.add('jaga_incinerator'),
      ),
      HomeMenuItem(
        id: 'jaga_tani',
        title: 'Jaga Tani',
        shortTitle: 'Jaga Tani',
        subtitle: 'Bantuan Pupuk',
        svgIcon: AkarIconName.jagaTani,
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
                totalServiceCount: allItems.length,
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
    );
  }

  group('HomeMenuGrid & AllServicesSheet (01C Clean White)', () {
    testWidgets(
      'renders 6 Clean White cards (3x2 with 8px spacing) without overflow in Light, Dark, and narrow 320x640 with 1.3x textScale',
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
        expect(delegate.crossAxisSpacing, 8);
        expect(delegate.mainAxisSpacing, 8);

        expect(find.byType(AkarMenuCard), findsNWidgets(6));
        expect(find.text('Perbarui Posisi'), findsOneWidget);
        expect(find.text('Swafoto & GPS'), findsOneWidget);
        expect(find.text('Bank Sampah'), findsOneWidget);
        expect(find.text('Lainnya'), findsOneWidget);
        expect(find.text('11 layanan'), findsOneWidget);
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
        expect(find.byType(AkarMenuCard), findsNWidgets(6));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'tapping Lainnya opens AllServicesSheet with 2 groups of Clean White cards and tapping a card closes sheet and triggers onTap',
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
        expect(find.text('Jaga Indonesia Pintar'), findsOneWidget);
        expect(find.text('Bantuan PIP Anak'), findsOneWidget);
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
