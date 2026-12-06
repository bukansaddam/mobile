import 'dart:math' as math;

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Kartu menu standar bergaya `01C Clean White (Tanpa Lingkaran)`:
/// - Permukaan bersih (`colors.surface`), radius `22`, border halus, tanpa lingkaran glow & tanpa dot subtitle.
/// - Badge ikon solid (`34×34`, radius `10`) di kiri atas dengan ikon SVG `Bold` putih.
/// - Judul maks 2 baris + subtitle rapat `4px` di bawah judul.
/// - Watermark ikon SVG `Bulk` miring `-12°` di kanan bawah.
class AkarMenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final AkarIconName icon;
  final Color accentColor;
  final VoidCallback onTap;
  final double? minHeight;
  final double watermarkSize;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  const AkarMenuCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.onTap,
    this.minHeight,
    this.watermarkSize = 64,
    this.padding = const EdgeInsets.all(12),
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final content = Stack(
      children: [
        Positioned(
          right: -8,
          bottom: -8,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: -12 * math.pi / 180,
              child: Opacity(
                opacity: colors.isDark ? 0.18 : 0.13,
                child: AkarSvgIcon(
                  icon,
                  style: AkarIconStyle.bulk,
                  size: watermarkSize,
                  color: accentColor,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AkarSvgIcon(
                  icon,
                  style: AkarIconStyle.bold,
                  size: 20,
                  color: colors.onPrimary,
                  cutoutColor: accentColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleMedium.copyWith(
                  color: colors.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelSmall.copyWith(
                  color: colors.textSecondary,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      label: semanticLabel ?? title.replaceAll('\n', ' '),
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Ink(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: colors.border),
              boxShadow: [
                BoxShadow(
                  color: colors.shadow.withValues(alpha: 0.05),
                  blurRadius: 12,
                  spreadRadius: -2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: minHeight != null
                  ? ConstrainedBox(
                      constraints: BoxConstraints(minHeight: minHeight!),
                      child: content,
                    )
                  : SizedBox.expand(child: content),
            ),
          ),
        ),
      ),
    );
  }
}
