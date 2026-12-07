import 'dart:math' as math;

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/activation/domain/entities/activation_activity.dart';
import 'package:material_ui/material_ui.dart';

class AnalisisSummaryChartCard extends StatelessWidget {
  final int totalTasks;
  final int totalAgendas;
  final int totalReports;
  final ValueChanged<ActivationStatus?>? onStatusCardTap;

  const AnalisisSummaryChartCard({
    super.key,
    required this.totalTasks,
    required this.totalAgendas,
    required this.totalReports,
    this.onStatusCardTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final maxVal = math
        .max(totalTasks, math.max(totalAgendas, totalReports))
        .toDouble();
    final safeMax = maxVal == 0 ? 1.0 : maxVal;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.04),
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
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.emerald.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AkarSvgIcon(
                  AkarIconName.analytics,
                  color: colors.emerald,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Grafik Status Kegiatan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Statistik perbandingan tugas, agenda, dan laporan',
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildMiniCard(
                    colors: colors,
                    count: totalTasks,
                    title: 'Daftar Tugas',
                    subtitle: 'Kegiatan aktif',
                    icon: AkarIconName.clipboard,
                    color: colors.primary,
                    onTap: () => onStatusCardTap?.call(null),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMiniCard(
                    colors: colors,
                    count: totalAgendas,
                    title: 'Agenda',
                    subtitle: 'Sedang jalan',
                    icon: AkarIconName.calendar,
                    color: colors.warning,
                    onTap: () =>
                        onStatusCardTap?.call(ActivationStatus.sedangBerjalan),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMiniCard(
                    colors: colors,
                    count: totalReports,
                    title: 'Laporan',
                    subtitle: 'Selesai',
                    icon: AkarIconName.document,
                    color: colors.success,
                    onTap: () =>
                        onStatusCardTap?.call(ActivationStatus.selesai),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              children: [
                _buildBarItem(
                  colors: colors,
                  label: 'Total Daftar Tugas',
                  value: totalTasks,
                  percentage: totalTasks / safeMax,
                  color: colors.primary,
                  icon: AkarIconName.clipboard,
                  onTap: () => onStatusCardTap?.call(null),
                ),
                const SizedBox(height: 14),
                _buildBarItem(
                  colors: colors,
                  label: 'Kegiatan Sedang Berjalan',
                  value: totalAgendas,
                  percentage: totalAgendas / safeMax,
                  color: colors.warning,
                  icon: AkarIconName.calendar,
                  onTap: () =>
                      onStatusCardTap?.call(ActivationStatus.sedangBerjalan),
                ),
                const SizedBox(height: 14),
                _buildBarItem(
                  colors: colors,
                  label: 'Kegiatan Selesai',
                  value: totalReports,
                  percentage: totalReports / safeMax,
                  color: colors.success,
                  icon: AkarIconName.document,
                  onTap: () => onStatusCardTap?.call(ActivationStatus.selesai),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniCard({
    required AppColorScheme colors,
    required int count,
    required String title,
    required String subtitle,
    required AkarIconName icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: AkarSvgIcon(icon, color: color, size: 16),
                  ),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 10,
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBarItem({
    required AppColorScheme colors,
    required String label,
    required int value,
    required double percentage,
    required Color color,
    required AkarIconName icon,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    AkarSvgIcon(icon, size: 16, color: color),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$value Item',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Stack(
              children: [
                Container(
                  height: 10,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: percentage.clamp(0.05, 1.0),
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(5),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.4),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
