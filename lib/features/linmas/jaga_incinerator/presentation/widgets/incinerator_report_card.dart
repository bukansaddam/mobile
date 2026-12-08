import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/utils/report_point_policy.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/report_point_badge.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/widgets/incinerator_ui_helpers.dart';
import 'package:material_ui/material_ui.dart';

class IncineratorReportCard extends StatelessWidget {
  final IncineratorReportEntity report;
  final VoidCallback onTap;

  const IncineratorReportCard({
    super.key,
    required this.report,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final conditionStyle = IncineratorUiHelpers.conditionStyle(
      report.conditionStatus,
      colors,
    );
    final statusStyle = IncineratorUiHelpers.reportStatusStyle(
      report.status,
      colors,
    );
    final pointInfo = ReportPointPolicy.resolve(
      category: ReportPointCategory.jagaIncinerator,
      statusCode: report.statusCode,
      apiPoints: report.pointsAwarded,
      timelineTypes: report.statusHistory.map((e) => e.status),
    );

    final previewText = (report.rejectionReason ?? '').trim().isNotEmpty
        ? report.rejectionReason!.trim()
        : (report.adminNotes ?? '').trim().isNotEmpty
        ? report.adminNotes!.trim()
        : report.description.trim();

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
                      color: conditionStyle.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: conditionStyle.border),
                    ),
                    alignment: Alignment.center,
                    child: AkarSvgIcon(
                      AkarIconName.jagaIncinerator,
                      style: AkarIconStyle.bulk,
                      color: conditionStyle.foreground,
                      size: 22,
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
                              flex: 3,
                              child: Text(
                                report.unitName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleMedium.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              flex: 2,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: statusStyle.background,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: statusStyle.border),
                                ),
                                child: Text(
                                  report.statusLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: statusStyle.foreground,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${report.locationSubtitle} · ${IncineratorUiHelpers.formatDateTime(report.createdAt)}',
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
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _MiniPill(
                    label: report.conditionStatus.label,
                    background: conditionStyle.background,
                    border: conditionStyle.border,
                    foreground: conditionStyle.foreground,
                  ),
                  if (report.urgencyLevel != null) ...[
                    Builder(
                      builder: (context) {
                        final uStyle = IncineratorUiHelpers.urgencyStyle(
                          report.urgencyLevel!,
                          colors,
                        );
                        return _MiniPill(
                          label: 'Urgensi: ${report.urgencyLevel!.label}',
                          background: uStyle.background,
                          border: uStyle.border,
                          foreground: uStyle.foreground,
                        );
                      },
                    ),
                  ],
                  if (pointInfo.isEarned) ReportPointBadge(info: pointInfo),
                ],
              ),
              if (previewText.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.border),
                  ),
                  child: Text(
                    previewText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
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

class _MiniPill extends StatelessWidget {
  final String label;
  final Color background;
  final Color border;
  final Color foreground;

  const _MiniPill({
    required this.label,
    required this.background,
    required this.border,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.labelSmall.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}
