import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:material_ui/material_ui.dart';

class EmptyStateView extends StatelessWidget {
  final AkarIconName icon;
  final String title;
  final String message;
  final String? actionTitle;
  final AkarIconName? actionIcon;
  final VoidCallback? onAction;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final bool scrollable;
  final EdgeInsetsGeometry padding;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionTitle,
    this.actionIcon,
    this.onAction,
    this.iconColor,
    this.iconBackgroundColor,
    this.scrollable = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return _StatusViewScaffold(
      icon: icon,
      iconColor: iconColor ?? colors.primaryDark,
      iconBackgroundColor: iconBackgroundColor ?? colors.primaryLight,
      title: title,
      message: message,
      actionTitle: actionTitle,
      actionIcon: actionIcon,
      onAction: onAction,
      scrollable: scrollable,
      padding: padding,
    );
  }
}

class ErrorStateView extends StatelessWidget {
  final String title;
  final String message;
  final String retryText;
  final VoidCallback? onRetry;
  final AkarIconName icon;
  final bool scrollable;
  final EdgeInsetsGeometry padding;

  const ErrorStateView({
    super.key,
    this.title = 'Gagal Memuat Data',
    required this.message,
    this.retryText = 'Coba Lagi',
    this.onRetry,
    this.icon = AkarIconName.cloudOff,
    this.scrollable = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return _StatusViewScaffold(
      icon: icon,
      iconColor: colors.error,
      iconBackgroundColor: colors.errorLight,
      title: title,
      message: message,
      actionTitle: onRetry != null ? retryText : null,
      actionIcon: onRetry != null ? AkarIconName.refresh : null,
      onAction: onRetry,
      scrollable: scrollable,
      padding: padding,
    );
  }
}

class _StatusViewScaffold extends StatelessWidget {
  final AkarIconName icon;
  final Color iconColor;
  final Color iconBackgroundColor;
  final String title;
  final String message;
  final String? actionTitle;
  final AkarIconName? actionIcon;
  final VoidCallback? onAction;
  final bool scrollable;
  final EdgeInsetsGeometry padding;

  const _StatusViewScaffold({
    required this.icon,
    required this.iconColor,
    required this.iconBackgroundColor,
    required this.title,
    required this.message,
    required this.scrollable,
    required this.padding,
    this.actionTitle,
    this.actionIcon,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final content = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: iconBackgroundColor,
                shape: BoxShape.circle,
              ),
              child: AkarSvgIcon(
                icon,
                style: AkarIconStyle.bulk,
                size: 40,
                color: iconColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.titleLarge.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
              ),
            ),
            if (actionTitle != null && onAction != null) ...[
              const SizedBox(height: 20),
              _buildActionButton(colors),
            ],
          ],
        ),
      ),
    );

    if (!scrollable) {
      return Padding(padding: padding, child: content);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final resolvedPadding = padding.resolve(Directionality.of(context));
        final verticalPadding = resolvedPadding.vertical;
        final minHeight = constraints.hasBoundedHeight
            ? (constraints.maxHeight - verticalPadding).clamp(
                0.0,
                double.infinity,
              )
            : 0.0;

        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: content,
          ),
        );
      },
    );
  }

  Widget _buildActionButton(AppColorScheme colors) {
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: AppTextStyles.button,
    );

    if (actionIcon == null) {
      return ElevatedButton(
        onPressed: onAction,
        style: buttonStyle,
        child: Text(actionTitle!),
      );
    }

    return ElevatedButton.icon(
      onPressed: onAction,
      icon: AkarSvgIcon(actionIcon!, size: 18, color: colors.onPrimary),
      label: Text(actionTitle!),
      style: buttonStyle,
    );
  }
}
