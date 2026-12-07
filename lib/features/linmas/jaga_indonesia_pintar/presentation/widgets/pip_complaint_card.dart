import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:material_ui/material_ui.dart';

/// Kartu ringkas tiket Pengaduan PIP yang mengikuti geometri [LaporanInsidentilCard],
/// dilengkapi strip balasan ringkas saat Tim Layanan PIP sudah menanggapi.
class PipComplaintCard extends StatelessWidget {
  final PipComplaintTicket ticket;
  final VoidCallback onTap;

  const PipComplaintCard({
    super.key,
    required this.ticket,
    required this.onTap,
  });

  static AkarIconName iconForCategory(PipComplaintCategory category) {
    return switch (category) {
      PipComplaintCategory.danaBelumCair => AkarIconName.pembayaran,
      PipComplaintCategory.kesalahanDataSk => AkarIconName.dataSiswa,
      PipComplaintCategory.kendalaDokumen => AkarIconName.dokumen,
      PipComplaintCategory.sanggahStatus => AkarIconName.laporanInsidentil,
      PipComplaintCategory.lainnya => AkarIconName.chat,
    };
  }

  static ({Color bg, Color fg}) statusPalette(
    PipComplaintStatus status,
    AppColorScheme colors,
  ) {
    return switch (status) {
      PipComplaintStatus.terkirim => (bg: colors.infoLight, fg: colors.info),
      PipComplaintStatus.diproses => (
        bg: colors.warningLight,
        fg: colors.warningDark,
      ),
      PipComplaintStatus.selesai => (
        bg: colors.primaryLight,
        fg: colors.primaryDark,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final palette = statusPalette(ticket.status, colors);
    final titleText = ticket.title.trim().isNotEmpty
        ? ticket.title.trim()
        : 'Pengaduan tanpa judul';
    final hasReply =
        ticket.adminReply != null && ticket.adminReply!.trim().isNotEmpty;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withAlpha(6),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final maxBadgeWidth = ((constraints.maxWidth - 62) * 0.44)
                        .clamp(0.0, double.infinity);

                    return Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colors.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: AkarSvgIcon(
                            iconForCategory(ticket.category),
                            style: AkarIconStyle.bulk,
                            size: 22,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                titleText,
                                style: AppTextStyles.titleMedium.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${ticket.ticketCode} · ${ticket.createdAtLabel}',
                                style: AppTextStyles.caption.copyWith(
                                  fontSize: 12,
                                  color: colors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxBadgeWidth),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: palette.bg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              ticket.status.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.labelSmall.copyWith(
                                color: palette.fg,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (hasReply) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: colors.primaryBorder),
                    ),
                    child: Row(
                      children: [
                        AkarSvgIcon(
                          AkarIconName.chat,
                          style: AkarIconStyle.bulk,
                          size: 14,
                          color: colors.primaryDark,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Tim Layanan PIP: ${ticket.adminReply!.trim()}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.primaryDark,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
