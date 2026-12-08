import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/presentation/utils/mijel_formatters.dart';
import 'package:material_ui/material_ui.dart';

class MijelDepositCard extends StatelessWidget {
  final MijelDepositEntity deposit;
  final VoidCallback onTap;

  const MijelDepositCard({
    super.key,
    required this.deposit,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final (badgeBg, badgeFg) = _statusColors(deposit.status, colors);

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.earth.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: AkarSvgIcon(
                      AkarIconName.jerrycan,
                      style: AkarIconStyle.bulk,
                      color: colors.earth,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                deposit.locationName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleMedium.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                deposit.statusLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: badgeFg,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          MijelFormatters.formatDateTime(deposit.createdAt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text.rich(
                    TextSpan(
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                      children: [
                        const TextSpan(text: 'Volume: '),
                        TextSpan(
                          text: MijelFormatters.formatVolume(
                            deposit.volumeLiter,
                          ),
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '·',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  Text.rich(
                    TextSpan(
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                      children: [
                        const TextSpan(text: 'Nilai: '),
                        TextSpan(
                          text: MijelFormatters.formatRupiah(deposit.totalValue),
                          style: TextStyle(
                            color: colors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (deposit.notes != null && deposit.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  deposit.notes!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  (Color, Color) _statusColors(
    MijelDepositStatus status,
    AppColorScheme colors,
  ) {
    switch (status) {
      case MijelDepositStatus.verified:
        return (colors.successLight, colors.success);
      case MijelDepositStatus.pending:
        return (colors.warningLight, colors.warningDark);
      case MijelDepositStatus.rejected:
        return (colors.errorLight, colors.errorDark);
    }
  }
}
