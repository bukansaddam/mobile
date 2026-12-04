import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

enum HomeMenuGroup { dailyOperations, programJaga }

class HomeMenuItem {
  final String id;
  final String title;
  final String shortTitle;
  final String subtitle;
  final String assetPath;
  final IconData fallbackIcon;
  final Color accentColor;
  final HomeMenuGroup group;
  final VoidCallback onTap;

  const HomeMenuItem({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.subtitle,
    required this.assetPath,
    required this.fallbackIcon,
    required this.accentColor,
    required this.group,
    required this.onTap,
  });
}

class HomeMenuCatalog {
  HomeMenuCatalog._();

  // shortcut: sementara pakai Material icon standar; ubah ke true saat aset ilustrasi menu siap dipakai penuh
  static const bool useIllustrationAssets = false;
  static const String moreIconAsset = 'assets/menu_icons/menu_lainnya.webp';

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
        subtitle: 'Swafoto & Lokasi',
        assetPath: 'assets/menu_icons/menu_perbarui_posisi.webp',
        fallbackIcon: Icons.co_present_rounded,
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
        subtitle: 'Catatan & Kegiatan',
        assetPath: 'assets/menu_icons/menu_laporan_harian.webp',
        fallbackIcon: Icons.assignment_rounded,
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
        shortTitle: 'Insidentil',
        subtitle: 'Kejadian Lapangan',
        assetPath: 'assets/menu_icons/menu_laporan_insidentil.webp',
        fallbackIcon: Icons.report_problem_rounded,
        accentColor: colors.error,
        group: HomeMenuGroup.dailyOperations,
        onTap: () {
          onBeforeNavigate();
          context.pushNamed('laporanInsidentil');
        },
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
        onTap: () {
          onBeforeNavigate();
          context.pushNamed('demografi');
        },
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
        onTap: () {
          onBeforeNavigate();
          context.pushNamed('bankSampah');
        },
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
        assetPath: 'assets/menu_icons/menu_jaga_tanah.webp',
        fallbackIcon: Icons.landscape_rounded,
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
        subtitle: 'Laporan & PIP',
        assetPath: 'assets/menu_icons/menu_jaga_indonesia_pintar.webp',
        fallbackIcon: Icons.school_rounded,
        accentColor: colors.indigo,
        group: HomeMenuGroup.programJaga,
        onTap: () {
          onBeforeNavigate();
          AppRouter.toJagaIndonesiaPintar(context);
        },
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
        assetPath: 'assets/menu_icons/menu_jaga_incinerator.webp',
        fallbackIcon: Icons.local_fire_department_rounded,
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
        assetPath: 'assets/menu_icons/menu_jaga_tani.webp',
        fallbackIcon: Icons.agriculture_rounded,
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
