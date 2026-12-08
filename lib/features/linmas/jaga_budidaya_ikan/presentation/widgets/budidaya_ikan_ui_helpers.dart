import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:material_ui/material_ui.dart';

class BudidayaIkanBadgeStyle {
  final Color background;
  final Color border;
  final Color foreground;

  const BudidayaIkanBadgeStyle({
    required this.background,
    required this.border,
    required this.foreground,
  });
}

class BudidayaIkanUiHelpers {
  BudidayaIkanUiHelpers._();

  static BudidayaIkanBadgeStyle conditionStyle(
    BudidayaIkanConditionStatus status,
    AppColorScheme colors,
  ) {
    return switch (status) {
      BudidayaIkanConditionStatus.normal => BudidayaIkanBadgeStyle(
        background: colors.successLight,
        border: colors.primaryBorder,
        foreground: colors.success,
      ),
      BudidayaIkanConditionStatus.maintenance => BudidayaIkanBadgeStyle(
        background: colors.warningLight,
        border: colors.warningBorder,
        foreground: colors.warningDark,
      ),
      BudidayaIkanConditionStatus.critical => BudidayaIkanBadgeStyle(
        background: colors.errorLight,
        border: colors.errorBorder,
        foreground: colors.errorDark,
      ),
      BudidayaIkanConditionStatus.inactive => BudidayaIkanBadgeStyle(
        background: colors.surfaceElevated,
        border: colors.border,
        foreground: colors.textSecondary,
      ),
    };
  }

  static BudidayaIkanBadgeStyle urgencyStyle(
    BudidayaIkanUrgencyLevel level,
    AppColorScheme colors,
  ) {
    return switch (level) {
      BudidayaIkanUrgencyLevel.low => BudidayaIkanBadgeStyle(
        background: colors.infoLight,
        border: colors.border,
        foreground: colors.info,
      ),
      BudidayaIkanUrgencyLevel.medium => BudidayaIkanBadgeStyle(
        background: colors.orangeLight,
        border: colors.warningBorder,
        foreground: colors.warningDark,
      ),
      BudidayaIkanUrgencyLevel.high => BudidayaIkanBadgeStyle(
        background: colors.errorLight,
        border: colors.errorBorder,
        foreground: colors.errorDark,
      ),
    };
  }

  static BudidayaIkanBadgeStyle statusStyle(
    BudidayaIkanReportStatus status,
    AppColorScheme colors,
  ) {
    return switch (status) {
      BudidayaIkanReportStatus.newReport ||
      BudidayaIkanReportStatus.pending => BudidayaIkanBadgeStyle(
        background: colors.warningLight,
        border: colors.warningBorder,
        foreground: colors.warningDark,
      ),
      BudidayaIkanReportStatus.verified => BudidayaIkanBadgeStyle(
        background: colors.infoLight,
        border: colors.border,
        foreground: colors.info,
      ),
      BudidayaIkanReportStatus.inProgress => BudidayaIkanBadgeStyle(
        background: colors.orangeLight,
        border: colors.warningBorder,
        foreground: colors.warningDark,
      ),
      BudidayaIkanReportStatus.completed => BudidayaIkanBadgeStyle(
        background: colors.successLight,
        border: colors.primaryBorder,
        foreground: colors.success,
      ),
      BudidayaIkanReportStatus.rejected ||
      BudidayaIkanReportStatus.cancelled => BudidayaIkanBadgeStyle(
        background: colors.errorLight,
        border: colors.errorBorder,
        foreground: colors.errorDark,
      ),
    };
  }

  static String formatDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final day = local.day.toString().padLeft(2, '0');
    final month = months[local.month - 1];
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day $month ${local.year} · $hour:$minute WIB';
  }

  static String formatDistance(double? meters) {
    if (meters == null || !meters.isFinite) return '';
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }
}
