import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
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
                    icon: Icon(Icons.close_rounded, color: colors.textSecondary),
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
    final cardExtent = 122.0 + ((textScale - 1.0).clamp(0.0, 1.0) * 28.0);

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
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: cardExtent,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) => _IllustratedServiceCard(
            item: items[index],
          ),
        ),
      ],
    );
  }
}

class _IllustratedServiceCard extends StatelessWidget {
  final HomeMenuItem item;

  const _IllustratedServiceCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surfaceVariant,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () {
          Navigator.of(context).pop();
          item.onTap();
        },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                right: -12,
                bottom: -14,
                child: Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    color: item.accentColor.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                right: HomeMenuCatalog.useIllustrationAssets ? 8 : 12,
                bottom: HomeMenuCatalog.useIllustrationAssets ? 8 : 12,
                child: HomeMenuCatalog.useIllustrationAssets
                    ? Image.asset(
                        item.assetPath,
                        width: 52,
                        height: 52,
                        cacheWidth: 156,
                        cacheHeight: 156,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Icon(
                          item.fallbackIcon,
                          color: item.accentColor,
                          size: 36,
                        ),
                      )
                    : Icon(
                        item.fallbackIcon,
                        color: item.accentColor,
                        size: 32,
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsets.only(right: 48),
                      child: Text(
                        item.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.2,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
