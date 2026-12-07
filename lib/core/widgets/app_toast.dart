import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Utility untuk menampilkan feedback non-blocking (SnackBar/Toast)
/// ketika TIDAK ADA aksi lanjutan yang membutuhkan keputusan pengguna.
class AppToast {
  AppToast._();

  static void showSuccess(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    final colors = context.appColors;
    _showSnackBar(
      context,
      message: message,
      backgroundColor: colors.isDark ? colors.surfaceElevated : colors.success,
      foregroundColor: colors.isDark ? colors.textPrimary : colors.onErrorSolid,
      iconColor: colors.isDark ? colors.success : colors.onErrorSolid,
      borderColor: colors.isDark
          ? colors.success.withValues(alpha: 0.45)
          : null,
      icon: AkarIconName.checkCircle,
      duration: duration,
    );
  }

  static void showError(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    final colors = context.appColors;
    _showSnackBar(
      context,
      message: message,
      backgroundColor: colors.isDark
          ? colors.surfaceElevated
          : colors.errorSolid,
      foregroundColor: colors.isDark ? colors.textPrimary : colors.onErrorSolid,
      iconColor: colors.isDark ? colors.error : colors.onErrorSolid,
      borderColor: colors.isDark ? colors.error.withValues(alpha: 0.45) : null,
      icon: AkarIconName.error,
      duration: duration,
    );
  }

  static void showWarning(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    final colors = context.appColors;
    _showSnackBar(
      context,
      message: message,
      backgroundColor: colors.isDark ? colors.surfaceElevated : colors.warning,
      foregroundColor: colors.isDark ? colors.textPrimary : colors.onErrorSolid,
      iconColor: colors.isDark ? colors.warning : colors.onErrorSolid,
      borderColor: colors.isDark
          ? colors.warning.withValues(alpha: 0.45)
          : null,
      icon: AkarIconName.warning,
      duration: duration,
    );
  }

  static void showInfo(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    final colors = context.appColors;
    _showSnackBar(
      context,
      message: message,
      backgroundColor: colors.isDark
          ? colors.surfaceElevated
          : colors.secondary,
      foregroundColor: colors.isDark ? colors.textPrimary : colors.onSecondary,
      iconColor: colors.isDark ? colors.info : colors.onSecondary,
      borderColor: colors.isDark ? colors.borderStrong : null,
      icon: AkarIconName.info,
      duration: duration,
    );
  }

  static void _showSnackBar(
    BuildContext context, {
    required String message,
    required Color backgroundColor,
    required Color foregroundColor,
    required Color iconColor,
    Color? borderColor,
    required AkarIconName icon,
    required Duration duration,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger.hideCurrentSnackBar();
    final cleanMessage = ErrorUtils.cleanExceptionMessage(message);
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            AkarSvgIcon(
              icon,
              style: AkarIconStyle.bold,
              color: iconColor,
              cutoutColor: backgroundColor,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                cleanMessage,
                style: TextStyle(
                  color: foregroundColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        elevation: 4,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: borderColor != null
              ? BorderSide(color: borderColor)
              : BorderSide.none,
        ),
        duration: duration,
      ),
    );
  }
}
