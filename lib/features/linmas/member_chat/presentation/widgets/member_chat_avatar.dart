import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:material_ui/material_ui.dart';

class MemberChatAvatar extends StatelessWidget {
  final String initials;
  final bool isGroup;
  final bool isOnline;
  final double size;

  const MemberChatAvatar({
    super.key,
    required this.initials,
    this.isGroup = false,
    this.isOnline = false,
    this.size = 46,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bgColor = isGroup ? colors.primaryLight : colors.infoLight;
    final fgColor = isGroup ? colors.primaryDark : colors.info;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: isGroup ? colors.primaryBorder : colors.border,
              ),
            ),
            alignment: Alignment.center,
            child: isGroup
                ? AkarSvgIcon(
                    AkarIconName.groups,
                    style: AkarIconStyle.bold,
                    color: fgColor,
                    cutoutColor: bgColor,
                    size: size * 0.5,
                  )
                : Text(
                    initials,
                    style: AppTextStyles.labelLarge.copyWith(
                      fontSize: size * 0.34,
                      fontWeight: FontWeight.w700,
                      color: fgColor,
                    ),
                  ),
          ),
          if (!isGroup && isOnline)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: colors.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.surface, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
