import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/theme/bloc/theme_bloc.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeModeSelectorTile extends StatelessWidget {
  const ThemeModeSelectorTile({super.key});

  static String labelFor(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'Ikuti Sistem';
      case ThemeMode.light:
        return 'Terang';
      case ThemeMode.dark:
        return 'Gelap';
    }
  }

  static AkarIconName svgIconFor(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return AkarIconName.themeAuto;
      case ThemeMode.light:
        return AkarIconName.lightMode;
      case ThemeMode.dark:
        return AkarIconName.darkMode;
    }
  }

  static ThemeBloc? maybeWatchBloc(BuildContext context) {
    try {
      return context.watch<ThemeBloc>();
    } catch (_) {
      return null;
    }
  }

  static ThemeBloc? maybeReadBloc(BuildContext context) {
    try {
      return context.read<ThemeBloc>();
    } catch (_) {
      return null;
    }
  }

  static void showSelectorSheet(BuildContext context) {
    final bloc = maybeReadBloc(context);
    final activeMode = bloc?.state.themeMode ?? ThemeMode.light;
    _openSelectorSheet(context, bloc, activeMode);
  }

  static void _openSelectorSheet(
    BuildContext context,
    ThemeBloc? bloc,
    ThemeMode activeMode,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        final colors = sheetContext.appColors;
        return SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border(
                top: BorderSide(color: colors.border),
                left: BorderSide(color: colors.border),
                right: BorderSide(color: colors.border),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                Text(
                  'Pilih Tema Tampilan',
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sesuaikan tampilan terang atau gelap sesuai kenyamanan mata Anda.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                _ThemeOptionTile(
                  mode: ThemeMode.system,
                  title: 'Ikuti Sistem',
                  subtitle: 'Otomatis mengikuti pengaturan perangkat',
                  icon: AkarIconName.themeAuto,
                  isSelected: activeMode == ThemeMode.system,
                  onTap: () {
                    bloc?.add(const ChangeThemeModeEvent(ThemeMode.system));
                    Navigator.of(sheetContext).pop();
                  },
                ),
                const SizedBox(height: 10),
                _ThemeOptionTile(
                  mode: ThemeMode.light,
                  title: 'Terang',
                  subtitle: 'Kontras tinggi untuk pemakaian luar ruangan',
                  icon: AkarIconName.lightMode,
                  isSelected: activeMode == ThemeMode.light,
                  onTap: () {
                    bloc?.add(const ChangeThemeModeEvent(ThemeMode.light));
                    Navigator.of(sheetContext).pop();
                  },
                ),
                const SizedBox(height: 10),
                _ThemeOptionTile(
                  mode: ThemeMode.dark,
                  title: 'Gelap',
                  subtitle: 'Palet Deep Slate Forest nyaman di malam hari',
                  icon: AkarIconName.darkMode,
                  isSelected: activeMode == ThemeMode.dark,
                  onTap: () {
                    bloc?.add(const ChangeThemeModeEvent(ThemeMode.dark));
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bloc = maybeWatchBloc(context);
    final activeMode = bloc?.state.themeMode ?? ThemeMode.light;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => _openSelectorSheet(context, bloc, activeMode),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: colors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AkarSvgIcon(
                  svgIconFor(activeMode),
                  style: AkarIconStyle.bold,
                  size: 20,
                  color: colors.primary,
                  cutoutColor: colors.primaryLight,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tema Tampilan',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      labelFor(activeMode),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              AkarSvgIcon(
                AkarIconName.chevronRight,
                color: colors.textMuted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  final ThemeMode mode;
  final String title;
  final String subtitle;
  final AkarIconName icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOptionTile({
    required this.mode,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: isSelected ? colors.primaryLight : colors.surfaceVariant,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? colors.primary : colors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? colors.primary.withValues(alpha: 0.16)
                      : colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AkarSvgIcon(
                  icon,
                  style: isSelected ? AkarIconStyle.bold : AkarIconStyle.outline,
                  size: 20,
                  color: isSelected ? colors.primaryDark : colors.textSecondary,
                  cutoutColor: isSelected
                      ? colors.primaryLight
                      : colors.surfaceElevated,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: isSelected
                            ? colors.primaryDark
                            : colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                AkarSvgIcon(
                  AkarIconName.checkCircle,
                  style: AkarIconStyle.bold,
                  color: colors.primary,
                  cutoutColor: colors.primaryLight,
                  size: 22,
                )
              else
                Icon(
                  Icons.radio_button_unchecked_rounded,
                  color: colors.textHint,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
