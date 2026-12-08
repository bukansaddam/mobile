import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/widgets/incinerator_ui_helpers.dart';
import 'package:material_ui/material_ui.dart';

class IncineratorStatusStepper extends StatelessWidget {
  final IncineratorReportStatus status;
  final List<IncineratorStatusHistoryEntity> history;

  const IncineratorStatusStepper({
    super.key,
    required this.status,
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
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
          Text(
            'Perkembangan Status Laporan',
            style: AppTextStyles.titleMedium.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          if (status.stepIndex >= 0)
            _FourStepProgressBar(activeStep: status.stepIndex)
          else
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colors.errorLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.errorBorder),
              ),
              child: Text(
                'Status akhir: ${status.label}',
                style: AppTextStyles.labelMedium.copyWith(
                  color: colors.errorDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          if (history.isEmpty)
            Text(
              'Belum ada riwayat perubahan status.',
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            )
          else
            for (var i = 0; i < history.length; i++)
              _TimelineRow(
                entry: history[i],
                isLatest: i == 0,
                isLast: i == history.length - 1,
              ),
        ],
      ),
    );
  }
}

class _FourStepProgressBar extends StatelessWidget {
  final int activeStep;

  const _FourStepProgressBar({required this.activeStep});

  static const _labels = [
    'Masuk',
    'Verifikasi',
    'Diproses',
    'Selesai',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: colors.primaryLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.primaryBorder),
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(4, (index) {
              final isCompleted = index < activeStep;
              final isCurrent = index == activeStep;
              final circleColor = (isCompleted || isCurrent)
                  ? colors.primary
                  : colors.borderStrong;
              final iconColor = (isCompleted || isCurrent)
                  ? colors.onPrimary
                  : colors.textSecondary;
              final icon = isCompleted
                  ? Icons.check_rounded
                  : switch (index) {
                      0 => Icons.send_rounded,
                      1 => Icons.verified_outlined,
                      2 => Icons.build_circle_outlined,
                      _ => Icons.check_circle_outline_rounded,
                    };

              return Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: index == 0
                          ? const SizedBox.shrink()
                          : Container(
                              height: 2,
                              margin: const EdgeInsets.only(right: 4),
                              color: index <= activeStep
                                  ? colors.primary
                                  : colors.borderStrong,
                            ),
                    ),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: circleColor,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(icon, size: 15, color: iconColor),
                    ),
                    Expanded(
                      child: index == 3
                          ? const SizedBox.shrink()
                          : Container(
                              height: 2,
                              margin: const EdgeInsets.only(left: 4),
                              color: index < activeStep
                                  ? colors.primary
                                  : colors.borderStrong,
                            ),
                    ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(4, (index) {
              final isActive = index <= activeStep;
              return Expanded(
                child: Text(
                  _labels[index],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: isActive ? colors.primaryDark : colors.textSecondary,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 11,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final IncineratorStatusHistoryEntity entry;
  final bool isLatest;
  final bool isLast;

  const _TimelineRow({
    required this.entry,
    required this.isLatest,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final dotColor = isLatest ? colors.primary : colors.borderStrong;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: colors.divider,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.statusLabel,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: isLatest ? colors.primaryDark : colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    IncineratorUiHelpers.formatDateTime(entry.createdAt),
                    style: AppTextStyles.caption.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  if (entry.note != null && entry.note!.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      entry.note!.trim(),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
