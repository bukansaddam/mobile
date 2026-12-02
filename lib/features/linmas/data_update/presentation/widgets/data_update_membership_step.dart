import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/features/linmas/data_update/domain/entities/member_category_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/widgets/jaga_tanah_field_label.dart';
import 'package:material_ui/material_ui.dart';

/// Langkah 5 wizard: pemilihan kategori keanggotaan Aslinmas menggunakan daftar lazy.
class DataUpdateMembershipStep extends StatelessWidget {
  final List<MemberCategoryEntity> categories;
  final String? selectedCategoryId;
  final String? errorText;
  final ValueChanged<MemberCategoryEntity> onSelectCategory;

  const DataUpdateMembershipStep({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.errorText,
    required this.onSelectCategory,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    if (categories.isEmpty) {
      return SingleChildScrollView(
        key: const ValueKey('data_update_step_membership'),
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MembershipHeader(colors: colors, errorText: errorText),
            const SizedBox(height: 16),
            _EmptyCategoriesView(colors: colors),
          ],
        ),
      );
    }

    return ListView.separated(
      key: const ValueKey('data_update_step_membership'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      itemCount: categories.length + 1,
      separatorBuilder: (context, index) =>
          SizedBox(height: index == 0 ? 12 : 10),
      itemBuilder: (context, index) {
        if (index == 0) {
          return _MembershipHeader(colors: colors, errorText: errorText);
        }
        final category = categories[index - 1];
        final isSelected =
            selectedCategoryId == category.id ||
            (selectedCategoryId != null &&
                selectedCategoryId!.isNotEmpty &&
                selectedCategoryId == category.code);
        return _MemberCategoryCard(
          category: category,
          isSelected: isSelected,
          onTap: () => onSelectCategory(category),
        );
      },
    );
  }
}

class _MembershipHeader extends StatelessWidget {
  final AppColorScheme colors;
  final String? errorText;

  const _MembershipHeader({required this.colors, required this.errorText});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const JagaTanahFieldLabel(label: 'Kategori Anggota'),
        const SizedBox(height: 6),
        Text(
          'Pilih peran keanggotaan yang paling sesuai dengan penugasan Anda saat ini.',
          style: AppTextStyles.bodySmall.copyWith(color: colors.textSecondary),
        ),
        if (errorText != null && errorText!.trim().isNotEmpty) ...[
          const SizedBox(height: 10),
          _CategoryErrorBanner(colors: colors, message: errorText!),
        ],
      ],
    );
  }
}

class _MemberCategoryCard extends StatelessWidget {
  final MemberCategoryEntity category;
  final bool isSelected;
  final VoidCallback onTap;

  const _MemberCategoryCard({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final description = category.description?.trim();

    return Semantics(
      button: true,
      selected: isSelected,
      label: category.name,
      child: MergeSemantics(
        child: Material(
          color: isSelected
              ? colors.primaryLight.withValues(alpha: colors.isDark ? 0.85 : 0.65)
              : colors.surface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? colors.primary : colors.border,
                    width: isSelected ? 1.6 : 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 22,
                        color: isSelected
                            ? colors.primaryDark
                            : colors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? colors.primaryDark
                                  : colors.textPrimary,
                            ),
                          ),
                          if (description != null && description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              description,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.textSecondary,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryErrorBanner extends StatelessWidget {
  final AppColorScheme colors;
  final String message;

  const _CategoryErrorBanner({required this.colors, required this.message});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: colors.errorLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.errorBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline_rounded, size: 16, color: colors.error),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.errorDark,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCategoriesView extends StatelessWidget {
  final AppColorScheme colors;

  const _EmptyCategoriesView({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.badge_outlined, size: 36, color: colors.textSecondary),
            const SizedBox(height: 10),
            Text(
              'Daftar kategori anggota belum tersedia saat ini.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
