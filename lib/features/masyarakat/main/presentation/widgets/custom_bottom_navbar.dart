import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:material_ui/material_ui.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTapTab;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTapTab,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      color: colors.surface,
      elevation: 12,
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: 64,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: _NavItem(
                icon: AkarIconName.home,
                label: 'Beranda',
                isSelected: currentIndex == 0,
                onTap: () => onTapTab(0),
              ),
            ),

            Expanded(
              child: _NavItem(
                icon: AkarIconName.clipboard,
                label: 'Pengaduan',
                isSelected: currentIndex == 1,
                onTap: () => onTapTab(1),
              ),
            ),

            const SizedBox(width: 48),

            Expanded(
              child: _NavItem(
                icon: AkarIconName.clock,
                label: 'Riwayat',
                isSelected: currentIndex == 3,
                onTap: () => onTapTab(3),
              ),
            ),

            Expanded(
              child: _NavItem(
                icon: AkarIconName.person,
                label: 'Profil',
                isSelected: currentIndex == 4,
                onTap: () => onTapTab(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final AkarIconName icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final Color color = isSelected ? colors.primary : colors.textSecondary;

    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          AkarSvgIcon(
            icon,
            style: isSelected ? AkarIconStyle.bold : AkarIconStyle.outline,
            color: color,
            cutoutColor: colors.surface,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
