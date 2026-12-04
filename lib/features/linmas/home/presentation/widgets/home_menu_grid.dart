import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/features/linmas/home/presentation/widgets/home_menu_item.dart';
import 'package:material_ui/material_ui.dart';

class HomeMenuGrid extends StatelessWidget {
  final List<HomeMenuItem> primaryItems;
  final VoidCallback onMoreTap;

  const HomeMenuGrid({
    super.key,
    required this.primaryItems,
    required this.onMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final extraTextHeight = ((textScale - 1.0).clamp(0.0, 1.0) * 26.0);
    final tileExtent = 88.0 + extraTextHeight;

    final visibleItems = primaryItems.take(7).toList();
    final totalSlots = visibleItems.length + 1;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: tileExtent,
      ),
      itemCount: totalSlots,
      itemBuilder: (context, index) {
        if (index == visibleItems.length) {
          return _HomeMenuGridTile(
            label: 'Lainnya',
            assetPath: HomeMenuCatalog.moreIconAsset,
            fallbackIcon: Icons.grid_view_rounded,
            fallbackColor: context.appColors.primary,
            onTap: onMoreTap,
          );
        }

        final item = visibleItems[index];
        return _HomeMenuGridTile(
          label: item.shortTitle,
          assetPath: item.assetPath,
          fallbackIcon: item.fallbackIcon,
          fallbackColor: item.accentColor,
          onTap: item.onTap,
        );
      },
    );
  }
}

class _HomeMenuGridTile extends StatelessWidget {
  final String label;
  final String assetPath;
  final IconData fallbackIcon;
  final Color fallbackColor;
  final VoidCallback onTap;

  const _HomeMenuGridTile({
    required this.label,
    required this.assetPath,
    required this.fallbackIcon,
    required this.fallbackColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  assetPath,
                  width: 38,
                  height: 38,
                  cacheWidth: 152,
                  cacheHeight: 152,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(
                    fallbackIcon,
                    color: fallbackColor,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 6),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.15,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
