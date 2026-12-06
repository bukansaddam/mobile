import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_menu_card.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/home/presentation/widgets/home_menu_item.dart';
import 'package:material_ui/material_ui.dart';

/// Grid 3×2 Menu Utama Beranda Linmas bergaya `01C Clean White (Tanpa Lingkaran)`.
class HomeMenuGrid extends StatelessWidget {
  final List<HomeMenuItem> primaryItems;
  final VoidCallback onMoreTap;
  final int? totalServiceCount;

  const HomeMenuGrid({
    super.key,
    required this.primaryItems,
    required this.onMoreTap,
    this.totalServiceCount,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final tileExtent = 138.0 + ((textScale - 1.0).clamp(0.0, 1.0) * 34.0);

    final visibleItems = primaryItems.take(5).toList();
    final totalSlots = visibleItems.length + 1;
    final moreSubtitle = totalServiceCount != null
        ? '$totalServiceCount layanan'
        : 'Semua layanan';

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
          return AkarMenuCard(
            title: 'Lainnya',
            subtitle: moreSubtitle,
            icon: AkarIconName.lainnya,
            accentColor: colors.primary,
            onTap: onMoreTap,
          );
        }

        final item = visibleItems[index];
        return AkarMenuCard(
          title: item.shortTitle,
          subtitle: item.subtitle,
          icon: item.svgIcon,
          accentColor: item.accentColor,
          onTap: item.onTap,
        );
      },
    );
  }
}
