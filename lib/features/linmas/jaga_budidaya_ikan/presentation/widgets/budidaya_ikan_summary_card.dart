import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:material_ui/material_ui.dart';

class BudidayaIkanSummaryCard extends StatelessWidget {
  final BudidayaIkanSummaryEntity summary;

  const BudidayaIkanSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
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
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.infoLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: AkarSvgIcon(
                  AkarIconName.jagaBudidayaIkan,
                  style: AkarIconStyle.bold,
                  color: colors.info,
                  cutoutColor: colors.infoLight,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan Kondisi Budidaya Ikan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Akumulasi laporan kondisi wilayah Anda · ${summary.verifiedCount} terverifikasi',
                      maxLines: 2,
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
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SummaryKpiBox(
                  label: 'Normal',
                  value: '${summary.normalCount} Lokasi',
                  background: colors.successLight,
                  borderColor: colors.primaryBorder,
                  labelColor: colors.success,
                  valueColor: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryKpiBox(
                  label: 'Perawatan',
                  value: '${summary.maintenanceCount} Lokasi',
                  background: colors.warningLight,
                  borderColor: colors.warningBorder,
                  labelColor: colors.warningDark,
                  valueColor: colors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryKpiBox(
                  label: 'Bermasalah',
                  value: '${summary.problemOrInactiveCount} Lokasi',
                  background: colors.errorLight,
                  borderColor: colors.errorBorder,
                  labelColor: colors.errorDark,
                  valueColor: colors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryKpiBox extends StatelessWidget {
  final String label;
  final String value;
  final Color background;
  final Color borderColor;
  final Color labelColor;
  final Color valueColor;

  const _SummaryKpiBox({
    required this.label,
    required this.value,
    required this.background,
    required this.borderColor,
    required this.labelColor,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSmall.copyWith(
              color: labelColor,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleMedium.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
