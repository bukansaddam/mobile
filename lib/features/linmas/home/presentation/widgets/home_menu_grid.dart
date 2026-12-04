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
    final extraTextHeight = ((textScale - 1.0).clamp(0.0, 1.0) * 28.0);
    final tileExtent = 74.0 + extraTextHeight;

    final visibleItems = primaryItems.take(5).toList();
    final totalSlots = visibleItems.length + 1;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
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
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Positioned(
                right: -12,
                bottom: -14,
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: fallbackColor.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                right: HomeMenuCatalog.useIllustrationAssets ? 6 : 9,
                bottom: HomeMenuCatalog.useIllustrationAssets ? 6 : 9,
                child: HomeMenuCatalog.useIllustrationAssets
                    ? Image.asset(
                        assetPath,
                        width: 38,
                        height: 38,
                        cacheWidth: 168,
                        cacheHeight: 168,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Icon(
                          fallbackIcon,
                          color: fallbackColor,
                          size: 24,
                        ),
                      )
                    : Icon(
                        fallbackIcon,
                        color: fallbackColor,
                        size: 24,
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
