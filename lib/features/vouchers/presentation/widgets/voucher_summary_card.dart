import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/profile/presentation/widgets/profile_points_card.dart';
import 'package:material_ui/material_ui.dart';

class VoucherSummaryCard extends StatelessWidget {
  final int currentPoints;
  final int availableCatalogCount;
  final int affordableCatalogCount;

  const VoucherSummaryCard({
    super.key,
    required this.currentPoints,
    required this.availableCatalogCount,
    required this.affordableCatalogCount,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final formattedPoints = ProfilePointsCard.formatPoints(currentPoints);

    final statusText = affordableCatalogCount > 0
        ? '$affordableCatalogCount dari $availableCatalogCount voucher katalog dapat ditukar'
        : 'Kumpulkan poin dari laporan untuk menukar voucher katalog';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.warningLight,
                  shape: BoxShape.circle,
                ),
                child: AkarSvgIcon(
                  AkarIconName.star,
                  style: AkarIconStyle.bold,
                  color: colors.earth,
                  cutoutColor: colors.warningLight,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Poin Anda',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formattedPoints,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: affordableCatalogCount > 0
                  ? colors.success
                  : colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
