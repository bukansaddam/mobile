import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:material_ui/material_ui.dart';

/// Banner Hero Kelayakan PIP dengan 4 state visual (Belum Mulai Seleksi,
/// Pendaftaran Dibuka, Mendapatkan PIP, dan Tidak Mendapatkan PIP) serta ilustrasi karakter siswa.
class PipHubBannerCard extends StatelessWidget {
  final PipAssistanceRecord record;
  final VoidCallback onActionTap;

  const PipHubBannerCard({
    super.key,
    required this.record,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final config = _resolveConfig(colors);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: config.gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: config.shadowColor.withValues(alpha: 0.25),
            blurRadius: 16,
            spreadRadius: -2,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 310;
            final artWidth = compact ? 86.0 : 104.0;
            final artHeight = compact ? 132.0 : 152.0;

            return Stack(
              children: [
                Positioned(
                  right: -18,
                  top: -22,
                  child: IgnorePointer(
                    child: Container(
                      width: 118,
                      height: 118,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.onPrimary.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 6,
                  bottom: 0,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: config.artOpacity,
                      child: Image.asset(
                        'assets/menu_icons/pip_banner_student.webp',
                        width: artWidth,
                        height: artHeight,
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomRight,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    18,
                    14,
                    artWidth + 14,
                    16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colors.onPrimary.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          config.pillLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        config.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleMedium.copyWith(
                          color: colors.onPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        config.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.onPrimary.withValues(alpha: 0.9),
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Material(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          onTap: onActionTap,
                          borderRadius: BorderRadius.circular(999),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 36),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 7,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      config.ctaLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.labelMedium.copyWith(
                                        color: colors.textPrimary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  AkarSvgIcon(
                                    AkarIconName.chevronRight,
                                    style: AkarIconStyle.outline,
                                    size: 15,
                                    color: colors.textPrimary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  _BannerVisualConfig _resolveConfig(AppColorScheme colors) {
    final amount = PipAssistanceRecord.formatRupiah(
      record.semesterAmountRupiah,
    );
    switch (record.eligibilityStatus) {
      case PipEligibilityStatus.notStarted:
        final deepBlue =
            Color.lerp(colors.info, colors.secondary, 0.35) ?? colors.info;
        return _BannerVisualConfig(
          pillLabel: 'Periode ${record.academicYear}',
          title: 'Seleksi Bantuan PIP\nBelum Dimulai',
          subtitle: 'Pendaftaran segera dibuka · Siapkan dokumen wajib',
          ctaLabel: 'Syarat & Ketentuan',
          gradientColors: [colors.info, deepBlue],
          shadowColor: colors.info,
          artOpacity: 1.0,
        );
      case PipEligibilityStatus.started:
        final needsData =
            record.student == null ||
            record.stage == PipStage.pendingStudentData;
        return _BannerVisualConfig(
          pillLabel: needsData ? 'Pendaftaran Dibuka' : 'Menunggu Seleksi',
          title: needsData
              ? 'Pendaftaran PIP\nSudah Dibuka'
              : 'Data Pendaftaran\nPIP Terkirim',
          subtitle: needsData
              ? 'Lengkapi data anak & dokumen untuk ikut seleksi'
              : 'Menunggu verifikasi & pengumuman penerima',
          ctaLabel: needsData ? 'Daftar Sekarang' : 'Selengkapnya',
          gradientColors: [colors.indigo, colors.primaryDark],
          shadowColor: colors.indigo,
          artOpacity: 1.0,
        );
      case PipEligibilityStatus.notEligible:
        final slateStart = colors.isDark
            ? colors.surfaceElevated
            : colors.textSecondary;
        final slateEnd = colors.secondary;
        return _BannerVisualConfig(
          pillLabel: 'Periode ${record.academicYear}',
          title: 'Belum Terdaftar\nPenerima PIP',
          subtitle: 'Belum masuk kuota periode ini · Pantau periode berikutnya',
          ctaLabel: 'Lihat Ketentuan',
          gradientColors: [slateStart, slateEnd],
          shadowColor: colors.secondary,
          artOpacity: 0.9,
        );
      case PipEligibilityStatus.eligible:
        final needsData = record.stage == PipStage.pendingStudentData;
        return _BannerVisualConfig(
          pillLabel: needsData ? 'Lolos Penerima PIP' : 'Penerima Aktif PIP',
          title: needsData
              ? 'Selamat! Anda Lolos\nBantuan PIP Anak'
              : 'PIP Mendukung\nPendidikan Anak Petugas',
          subtitle: needsData
              ? '$amount / semester · Lengkapi data anak'
              : 'Bantuan $amount / semester',
          ctaLabel: needsData ? 'Lanjutkan' : 'Selengkapnya',
          gradientColors: [colors.primary, colors.primaryDark],
          shadowColor: colors.primary,
          artOpacity: 1.0,
        );
    }
  }
}

class _BannerVisualConfig {
  final String pillLabel;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final List<Color> gradientColors;
  final Color shadowColor;
  final double artOpacity;

  const _BannerVisualConfig({
    required this.pillLabel,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.gradientColors,
    required this.shadowColor,
    required this.artOpacity,
  });
}
