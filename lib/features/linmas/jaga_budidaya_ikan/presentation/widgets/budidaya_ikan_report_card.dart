import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/utils/report_point_policy.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/report_point_badge.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/widgets/budidaya_ikan_ui_helpers.dart';
import 'package:material_ui/material_ui.dart';

class BudidayaIkanReportCard extends StatelessWidget {
  final BudidayaIkanReportEntity report;
  final VoidCallback onTap;

  const BudidayaIkanReportCard({
    super.key,
    required this.report,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final condStyle = BudidayaIkanUiHelpers.conditionStyle(
      report.conditionStatus,
      colors,
    );
    final statusStyle = BudidayaIkanUiHelpers.statusStyle(report.status, colors);
    final pointInfo = ReportPointPolicy.resolve(
      category: ReportPointCategory.jagaBudidayaIkan,
      statusCode: report.statusCode,
      apiPoints: report.pointsAwarded,
    );

    final urgencySuffix =
        report.conditionStatus != BudidayaIkanConditionStatus.normal &&
            report.urgencyLevel != null
        ? ' · ${report.urgencyLevel!.label}'
        : '';

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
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
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: condStyle.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: condStyle.border),
                    ),
                    alignment: Alignment.center,
                    child: AkarSvgIcon(
                      AkarIconName.jagaBudidayaIkan,
                      style: AkarIconStyle.bold,
                      color: condStyle.foreground,
                      cutoutColor: condStyle.background,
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
                                report.siteName,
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
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: statusStyle.background,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: statusStyle.border),
                              ),
                              child: Text(
                                report.statusLabel,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: statusStyle.foreground,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${report.budidayaSubtitle} · ${report.locationSubtitle}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: condStyle.background,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: condStyle.border),
                              ),
                              child: Text(
                                '${report.conditionStatus.shortLabel}$urgencySuffix',
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: condStyle.foreground,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10.5,
                                ),
                              ),
                            ),
                            if (pointInfo.state != ReportPointState.notEligible)
                              ReportPointBadge(info: pointInfo),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                report.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (report.adminNotes != null &&
                  report.adminNotes!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.primaryBorder),
                  ),
                  child: Text(
                    'Admin Wilayah: ${report.adminNotes!}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.primaryDark,
                    ),
                  ),
                ),
              ] else if (report.rejectionReason != null &&
                  report.rejectionReason!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.errorLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.errorBorder),
                  ),
                  child: Text(
                    'Alasan Ditolak: ${report.rejectionReason!}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.errorDark,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
