import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/widgets/incinerator_ui_helpers.dart';
import 'package:material_ui/material_ui.dart';

class IncineratorConditionChips extends StatelessWidget {
  final IncineratorConditionStatus selected;
  final ValueChanged<IncineratorConditionStatus> onSelected;

  const IncineratorConditionChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: IncineratorConditionStatus.values.map((condition) {
        final isSelected = selected == condition;
        final style = IncineratorUiHelpers.conditionStyle(condition, colors);

        return ChoiceChip(
          label: Text(condition.label),
          selected: isSelected,
          onSelected: (_) => onSelected(condition),
          selectedColor: style.background,
          backgroundColor: colors.surface,
          side: BorderSide(
            color: isSelected ? style.border : colors.border,
            width: isSelected ? 1.5 : 1,
          ),
          labelStyle: AppTextStyles.labelMedium.copyWith(
            color: isSelected ? style.foreground : colors.textSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        );
      }).toList(),
    );
  }
}

class IncineratorIssueChips extends StatelessWidget {
  final List<IncineratorIssueTag> selectedTags;
  final ValueChanged<IncineratorIssueTag> onToggle;

  const IncineratorIssueChips({
    super.key,
    required this.selectedTags,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: IncineratorIssueTag.values.map((tag) {
        final isSelected = selectedTags.contains(tag);
        return FilterChip(
          label: Text(tag.label),
          selected: isSelected,
          onSelected: (_) => onToggle(tag),
          selectedColor: colors.orangeLight,
          checkmarkColor: colors.warningDark,
          backgroundColor: colors.surface,
          side: BorderSide(
            color: isSelected ? colors.warningBorder : colors.border,
          ),
          labelStyle: AppTextStyles.labelMedium.copyWith(
            color: isSelected ? colors.warningDark : colors.textSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        );
      }).toList(),
    );
  }
}

class IncineratorUrgencyChips extends StatelessWidget {
  final IncineratorUrgencyLevel? selected;
  final ValueChanged<IncineratorUrgencyLevel> onSelected;

  const IncineratorUrgencyChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: IncineratorUrgencyLevel.values.map((level) {
        final isSelected = selected == level;
        final style = IncineratorUiHelpers.urgencyStyle(level, colors);

        return ChoiceChip(
          label: Text(level.label),
          selected: isSelected,
          onSelected: (_) => onSelected(level),
          selectedColor: style.background,
          backgroundColor: colors.surface,
          side: BorderSide(
            color: isSelected ? style.border : colors.border,
            width: isSelected ? 1.5 : 1,
          ),
          labelStyle: AppTextStyles.labelMedium.copyWith(
            color: isSelected ? style.foreground : colors.textSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        );
      }).toList(),
    );
  }
}
