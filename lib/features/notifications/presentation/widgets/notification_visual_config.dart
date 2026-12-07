import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/notifications/domain/entities/app_notification_entity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class NotificationVisualConfig {
  final AkarIconName icon;
  final Color iconColor;
  final Color chipBgColor;
  final Color chipTextColor;
  final String categoryLabel;

  const NotificationVisualConfig({
    required this.icon,
    required this.iconColor,
    required this.chipBgColor,
    required this.chipTextColor,
    required this.categoryLabel,
  });

  factory NotificationVisualConfig.fromEntity(
    AppNotificationEntity item,
    AppColorScheme colors,
  ) {
    if (item.severity == NotificationSeverity.critical ||
        item.isEmergencyReport) {
      return NotificationVisualConfig(
        icon: AkarIconName.emergency,
        iconColor: colors.error,
        chipBgColor: colors.errorLight,
        chipTextColor: colors.error,
        categoryLabel: 'Darurat',
      );
    }

    if (item.kind == 'jaga_tanah_rejected') {
      return NotificationVisualConfig(
        icon: AkarIconName.gavel,
        iconColor: colors.error,
        chipBgColor: colors.errorLight,
        chipTextColor: colors.error,
        categoryLabel: 'Jaga Tanah',
      );
    }

    if (item.kind.contains('escalation') ||
        item.severity == NotificationSeverity.warning) {
      return NotificationVisualConfig(
        icon: AkarIconName.warning,
        iconColor: colors.earth,
        chipBgColor: colors.warningLight,
        chipTextColor: colors.warningDark,
        categoryLabel: 'Eskalasi',
      );
    }

    if (item.isJagaTanah) {
      return NotificationVisualConfig(
        icon: AkarIconName.landPin,
        iconColor: colors.primaryDark,
        chipBgColor: colors.primaryLight,
        chipTextColor: colors.primaryDark,
        categoryLabel: 'Jaga Tanah',
      );
    }

    if (item.isActivation) {
      return NotificationVisualConfig(
        icon: AkarIconName.campaign,
        iconColor: colors.info,
        chipBgColor: colors.infoLight,
        chipTextColor: colors.secondary,
        categoryLabel: 'Aktivasi',
      );
    }

    if (item.isLinmasOffer) {
      return NotificationVisualConfig(
        icon: AkarIconName.shield,
        iconColor: colors.primaryDark,
        chipBgColor: colors.primaryLight,
        chipTextColor: colors.primaryDark,
        categoryLabel: 'Ajakan Aslinmas',
      );
    }

    if (item.isLinmasApplicationStatus) {
      return NotificationVisualConfig(
        icon: AkarIconName.shield,
        iconColor: colors.primaryDark,
        chipBgColor: colors.primaryLight,
        chipTextColor: colors.primaryDark,
        categoryLabel: 'Pengajuan Aslinmas',
      );
    }

    if (item.isRegularReport) {
      return NotificationVisualConfig(
        icon: AkarIconName.clipboard,
        iconColor: colors.info,
        chipBgColor: colors.infoLight,
        chipTextColor: colors.secondary,
        categoryLabel: 'Pengaduan',
      );
    }

    return NotificationVisualConfig(
      icon: AkarIconName.notification,
      iconColor: colors.secondary,
      chipBgColor: colors.surfaceElevated,
      chipTextColor: colors.textPrimary,
      categoryLabel: 'Informasi',
    );
  }

  static String formatRelativeTime(DateTime? dateTime) {
    if (dateTime == null) return '-';
    final local = dateTime.toLocal();
    final diff = DateTime.now().difference(local);
    if (diff.inSeconds < 60) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mnt lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hr lalu';
    return formatDateOnly(local);
  }

  static String formatDateOnly(DateTime dateTime) {
    try {
      return DateFormat('dd MMM yyyy', 'id_ID').format(dateTime.toLocal());
    } catch (_) {
      return DateFormat('dd MMM yyyy').format(dateTime.toLocal());
    }
  }

  static String formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return '-';
    final local = dateTime.toLocal();
    try {
      return '${DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(local)} WIB';
    } catch (_) {
      return '${DateFormat('dd MMM yyyy, HH:mm').format(local)} WIB';
    }
  }
}
