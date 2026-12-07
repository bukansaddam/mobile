import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_menu_card.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/home/presentation/widgets/home_menu_item.dart';
import 'package:material_ui/material_ui.dart';

class AllServicesSheet extends StatelessWidget {
  final List<HomeMenuItem> dailyItems;
  final List<HomeMenuItem> jagaItems;

  const AllServicesSheet({
    super.key,
    required this.dailyItems,
    required this.jagaItems,
  });

  static Future<void> show(
    BuildContext context, {
    required List<HomeMenuItem> dailyItems,
    required List<HomeMenuItem> jagaItems,
  }) {
    final colors = context.appColors;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AllServicesSheet(
        dailyItems: dailyItems,
        jagaItems: jagaItems,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.borderStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Semua Layanan',
                      style: AppTextStyles.headlineSmall.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: AkarSvgIcon(
                      AkarIconName.close,
                      color: colors.textSecondary,
                      size: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _ServiceGroupSection(
                title: 'Operasional Harian',
                items: dailyItems,
              ),
              const SizedBox(height: 20),
              _ServiceGroupSection(
                title: 'Program Jaga',
                items: jagaItems,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceGroupSection extends StatelessWidget {
  final String title;
  final List<HomeMenuItem> items;

  const _ServiceGroupSection({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final cardExtent = 132.0 + ((textScale - 1.0).clamp(0.0, 1.0) * 32.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.titleMedium.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: cardExtent,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return AkarMenuCard(
              title: item.title,
              subtitle: item.subtitle,
              icon: item.svgIcon,
              accentColor: item.accentColor,
              watermarkSize: 70,
              padding: const EdgeInsets.all(14),
              onTap: () {
                Navigator.of(context).pop();
                item.onTap();
              },
            );
          },
        ),
      ],
    );
  }
}
