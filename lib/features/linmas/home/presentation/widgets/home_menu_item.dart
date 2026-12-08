import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum HomeMenuGroup { dailyOperations, programJaga }

class HomeMenuItem {
  final String id;
  final String title;
  final String shortTitle;
  final String subtitle;
  final AkarIconName svgIcon;
  final Color accentColor;
  final HomeMenuGroup group;
  final VoidCallback onTap;

  const HomeMenuItem({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.subtitle,
    required this.svgIcon,
    required this.accentColor,
    required this.group,
    required this.onTap,
  });
}

class HomeMenuCatalog {
  HomeMenuCatalog._();

  static List<HomeMenuItem> buildAllItems(
    BuildContext context, {
    required VoidCallback onBeforeNavigate,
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
        onTap: () {
          onBeforeNavigate();
          context.pushNamed('presensi');
        },
      ),
      HomeMenuItem(
        id: 'laporan_harian',
        title: 'Laporan Harian',
        shortTitle: 'Laporan Harian',
        subtitle: 'Kegiatan rutin',
        svgIcon: AkarIconName.laporanHarian,
        accentColor: colors.indigo,
        group: HomeMenuGroup.dailyOperations,
        onTap: () {
          onBeforeNavigate();
          context.pushNamed('rondaMalam');
        },
      ),
      HomeMenuItem(
        id: 'laporan_insidentil',
        title: 'Laporan Insidentil',
        shortTitle: 'Laporan Insidentil',
        subtitle: 'Kejadian',
        svgIcon: AkarIconName.laporanInsidentil,
        accentColor: colors.error,
        group: HomeMenuGroup.dailyOperations,
        onTap: () {
          onBeforeNavigate();
          context.pushNamed('laporanInsidentil');
        },
      ),
      HomeMenuItem(
        id: 'mijel',
        title: 'Mijel',
        shortTitle: 'Mijel',
        subtitle: 'Minyak jelantah',
        svgIcon: AkarIconName.jerrycan,
        accentColor: colors.earth,
        group: HomeMenuGroup.dailyOperations,
        onTap: () {
          onBeforeNavigate();
          context.pushNamed(AppRouter.mijel);
        },
      ),
      HomeMenuItem(
        id: 'bank_sampah',
        title: 'Bank Sampah',
        shortTitle: 'Bank Sampah',
        subtitle: 'Setor & lapor',
        svgIcon: AkarIconName.bankSampah,
        accentColor: colors.info,
        group: HomeMenuGroup.dailyOperations,
        onTap: () {
          onBeforeNavigate();
          context.pushNamed('bankSampah');
        },
      ),
      HomeMenuItem(
        id: 'demografi',
        title: 'Demografi',
        shortTitle: 'Demografi',
        subtitle: 'Tokoh sekitar',
        svgIcon: AkarIconName.demografi,
        accentColor: colors.emerald,
        group: HomeMenuGroup.dailyOperations,
        onTap: () {
          onBeforeNavigate();
          context.pushNamed('demografi');
        },
      ),
      HomeMenuItem(
        id: 'pembayaran',
        title: 'Layanan Pembayaran',
        shortTitle: 'Pembayaran',
        subtitle: 'Tagihan & Transaksi',
        svgIcon: AkarIconName.pembayaran,
        accentColor: colors.primary,
        group: HomeMenuGroup.dailyOperations,
        onTap: () {
          onBeforeNavigate();
          AppRouter.toPaymentHub(context);
        },
      ),
      HomeMenuItem(
        id: 'jaga_tanah',
        title: 'Jaga Tanah',
        shortTitle: 'Jaga Tanah',
        subtitle: 'Aset Tanah',
        svgIcon: AkarIconName.jagaTanah,
        accentColor: colors.earth,
        group: HomeMenuGroup.programJaga,
        onTap: () {
          onBeforeNavigate();
          context.pushNamed('jagaTanah');
        },
      ),
      HomeMenuItem(
        id: 'jaga_indonesia_pintar',
        title: 'Jaga Indonesia Pintar',
        shortTitle: 'Jaga Indo Pintar',
        subtitle: 'Bantuan PIP Anak',
        svgIcon: AkarIconName.jagaIndonesiaPintar,
        accentColor: colors.indigo,
        group: HomeMenuGroup.programJaga,
        onTap: () {
          onBeforeNavigate();
          AppRouter.toJagaIndonesiaPintar(context);
        },
      ),
      HomeMenuItem(
        id: 'bansos',
        title: 'Bantuan Sosial',
        shortTitle: 'Bantuan Sosial',
        subtitle: 'Lapor terima',
        svgIcon: AkarIconName.box,
        accentColor: colors.primary,
        group: HomeMenuGroup.programJaga,
        onTap: () {
          onBeforeNavigate();
          AppRouter.toBansos(context);
        },
      ),
      HomeMenuItem(
        id: 'jaga_budidaya_ikan',
        title: 'Jaga Budidaya Ikan',
        shortTitle: 'Budidaya Ikan',
        subtitle: 'Panen & Kolam',
        svgIcon: AkarIconName.jagaBudidayaIkan,
        accentColor: colors.info,
        group: HomeMenuGroup.programJaga,
        onTap: () {
          onBeforeNavigate();
          AppToast.showInfo(
            context,
            message: 'Fitur Jaga Budidaya Ikan segera hadir pada tahap berikutnya.',
          );
        },
      ),
      HomeMenuItem(
        id: 'jaga_incinerator',
        title: 'Jaga Incinerator',
        shortTitle: 'Incinerator',
        subtitle: 'Kondisi Unit',
        svgIcon: AkarIconName.jagaIncinerator,
        accentColor: colors.orange,
        group: HomeMenuGroup.programJaga,
        onTap: () {
          onBeforeNavigate();
          AppToast.showInfo(
            context,
            message: 'Fitur Jaga Incinerator segera hadir pada tahap berikutnya.',
          );
        },
      ),
      HomeMenuItem(
        id: 'jaga_tani',
        title: 'Jaga Tani',
        shortTitle: 'Jaga Tani',
        subtitle: 'Bantuan Pupuk',
        svgIcon: AkarIconName.jagaTani,
        accentColor: colors.success,
        group: HomeMenuGroup.programJaga,
        onTap: () {
          onBeforeNavigate();
          AppToast.showInfo(
            context,
            message: 'Fitur Jaga Tani segera hadir pada tahap berikutnya.',
          );
        },
      ),
    ];
  }
}
