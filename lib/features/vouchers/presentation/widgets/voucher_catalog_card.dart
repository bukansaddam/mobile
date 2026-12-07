import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/vouchers/presentation/models/voucher_catalog_models.dart';
import 'package:material_ui/material_ui.dart';

class VoucherCatalogCard extends StatelessWidget {
  final VoucherCatalogItem item;
  final int currentPoints;
  final VoidCallback onRedeemTap;

  const VoucherCatalogCard({
    super.key,
    required this.item,
    required this.currentPoints,
    required this.onRedeemTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasQuota = item.quotaRemaining > 0;
    final hasEnoughPoints = currentPoints >= item.pointsCost;
    final canRedeem = hasQuota && hasEnoughPoints;
    final pointsShortage = item.pointsCost - currentPoints;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: canRedeem ? colors.primaryBorder : colors.border,
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              JagaStatusBadge(
                label: '${item.pointsCost} Poin',
                foregroundColor: colors.primaryDark,
                backgroundColor: colors.primaryLight,
              ),
              JagaStatusBadge(
                label: item.category,
                foregroundColor: colors.textSecondary,
                backgroundColor: colors.surfaceVariant,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AkarSvgIcon(
                  item.icon,
                  style: AkarIconStyle.bold,
                  color: colors.primaryDark,
                  cutoutColor: colors.primaryLight,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.partnerName,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.description,
            style: TextStyle(
              fontSize: 12.5,
              color: colors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                hasQuota ? 'Sisa kuota: ${item.quotaRemaining}' : 'Kuota Habis',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: hasQuota ? colors.textMuted : colors.error,
                ),
              ),
              Text(
                item.validUntilLabel,
                style: TextStyle(fontSize: 12, color: colors.textMuted),
              ),
            ],
          ),
          if (!hasEnoughPoints && hasQuota) ...[
            const SizedBox(height: 8),
            Text(
              'Kurang $pointsShortage poin',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: colors.warningDark,
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: canRedeem ? onRedeemTap : null,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 48),
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                disabledBackgroundColor: colors.surfaceVariant,
                disabledForegroundColor: colors.textDisabled,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Tukar',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
