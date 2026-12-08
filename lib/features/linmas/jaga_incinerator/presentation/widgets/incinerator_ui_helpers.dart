import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class IncineratorBadgeStyle {
  final Color background;
  final Color border;
  final Color foreground;

  const IncineratorBadgeStyle({
    required this.background,
    required this.border,
    required this.foreground,
  });
}

class IncineratorUiHelpers {
  IncineratorUiHelpers._();

  static IncineratorBadgeStyle conditionStyle(
    IncineratorConditionStatus condition,
    AppColorScheme colors,
  ) {
    return switch (condition) {
      IncineratorConditionStatus.normal => IncineratorBadgeStyle(
        background: colors.successLight,
        border: colors.primaryBorder,
        foreground: colors.success,
      ),
      IncineratorConditionStatus.maintenance => IncineratorBadgeStyle(
        background: colors.warningLight,
        border: colors.warningBorder,
        foreground: colors.warningDark,
      ),
      IncineratorConditionStatus.broken => IncineratorBadgeStyle(
        background: colors.errorLight,
        border: colors.errorBorder,
        foreground: colors.errorDark,
      ),
      IncineratorConditionStatus.inactive => IncineratorBadgeStyle(
        background: colors.surfaceElevated,
        border: colors.borderStrong,
        foreground: colors.textSecondary,
      ),
    };
  }

  static IncineratorBadgeStyle urgencyStyle(
    IncineratorUrgencyLevel urgency,
    AppColorScheme colors,
  ) {
    return switch (urgency) {
      IncineratorUrgencyLevel.low => IncineratorBadgeStyle(
        background: colors.infoLight,
        border: colors.borderStrong,
        foreground: colors.info,
      ),
      IncineratorUrgencyLevel.medium => IncineratorBadgeStyle(
        background: colors.orangeLight,
        border: colors.warningBorder,
        foreground: colors.warningDark,
      ),
      IncineratorUrgencyLevel.high => IncineratorBadgeStyle(
        background: colors.errorLight,
        border: colors.errorBorder,
        foreground: colors.errorDark,
      ),
    };
  }

  static IncineratorBadgeStyle reportStatusStyle(
    IncineratorReportStatus status,
    AppColorScheme colors,
  ) {
    return switch (status) {
      IncineratorReportStatus.newReport ||
      IncineratorReportStatus.pending => IncineratorBadgeStyle(
        background: colors.warningLight,
        border: colors.warningBorder,
        foreground: colors.warningDark,
      ),
      IncineratorReportStatus.verified => IncineratorBadgeStyle(
        background: colors.infoLight,
        border: colors.borderStrong,
        foreground: colors.info,
      ),
      IncineratorReportStatus.inProgress => IncineratorBadgeStyle(
        background: colors.orangeLight,
        border: colors.warningBorder,
        foreground: colors.warningDark,
      ),
      IncineratorReportStatus.completed => IncineratorBadgeStyle(
        background: colors.successLight,
        border: colors.primaryBorder,
        foreground: colors.success,
      ),
      IncineratorReportStatus.rejected ||
      IncineratorReportStatus.cancelled => IncineratorBadgeStyle(
        background: colors.errorLight,
        border: colors.errorBorder,
        foreground: colors.errorDark,
      ),
    };
  }

  static AkarIconName reportStatusIcon(IncineratorReportStatus status) {
    return switch (status) {
      IncineratorReportStatus.newReport ||
      IncineratorReportStatus.pending => AkarIconName.hourglass,
      IncineratorReportStatus.verified => AkarIconName.checkCircle,
      IncineratorReportStatus.inProgress => AkarIconName.sync,
      IncineratorReportStatus.completed => AkarIconName.checkCircle,
      IncineratorReportStatus.rejected ||
      IncineratorReportStatus.cancelled => AkarIconName.cancel,
    };
  }

  static String formatDistance(double? meters) {
    if (meters == null || !meters.isFinite) return '';
    if (meters < 1000) return '${meters.round()} m';
    final km = (meters / 1000).toStringAsFixed(1).replaceAll('.', ',');
    return '$km km';
  }

  static String formatDateTime(DateTime dateTime) {
    try {
      return DateFormat('dd MMM yyyy · HH:mm', 'id_ID').format(dateTime);
    } catch (_) {
      return DateFormat('dd MMM yyyy · HH:mm').format(dateTime);
    }
  }

  static String formatCoordinates(double lat, double lng) {
    return '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
  }
}
