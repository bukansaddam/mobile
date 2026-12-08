import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/widgets/budidaya_ikan_ui_helpers.dart';
import 'package:material_ui/material_ui.dart';

class BudidayaIkanFishTypeDropdown extends StatelessWidget {
  final BudidayaIkanFishType selected;
  final ValueChanged<BudidayaIkanFishType> onSelected;

  const BudidayaIkanFishTypeDropdown({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return InputDecorator(
      decoration: _dropdownDecoration(colors, hasError: false),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<BudidayaIkanFishType>(
          value: selected,
          isExpanded: true,
          isDense: true,
          dropdownColor: colors.surface,
          borderRadius: BorderRadius.circular(14),
          icon: AkarSvgIcon(
            AkarIconName.chevronDown,
            color: colors.textSecondary,
            size: 18,
          ),
          items: BudidayaIkanFishType.values.map((fish) {
            return DropdownMenuItem<BudidayaIkanFishType>(
              value: fish,
              child: Text(
                fish.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) onSelected(value);
          },
        ),
      ),
    );
  }
}

class BudidayaIkanStageDropdown extends StatelessWidget {
  final BudidayaIkanStage selected;
  final ValueChanged<BudidayaIkanStage> onSelected;

  const BudidayaIkanStageDropdown({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return InputDecorator(
      decoration: _dropdownDecoration(colors, hasError: false),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<BudidayaIkanStage>(
          value: selected,
          isExpanded: true,
          isDense: true,
          dropdownColor: colors.surface,
          borderRadius: BorderRadius.circular(14),
          icon: AkarSvgIcon(
            AkarIconName.chevronDown,
            color: colors.textSecondary,
            size: 18,
          ),
          items: BudidayaIkanStage.values.map((stage) {
            return DropdownMenuItem<BudidayaIkanStage>(
              value: stage,
              child: Text(
                stage.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) onSelected(value);
          },
        ),
      ),
    );
  }
}

class BudidayaIkanConditionDropdown extends StatelessWidget {
  final BudidayaIkanConditionStatus selected;
  final ValueChanged<BudidayaIkanConditionStatus> onSelected;

  const BudidayaIkanConditionDropdown({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return InputDecorator(
      decoration: _dropdownDecoration(colors, hasError: false),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<BudidayaIkanConditionStatus>(
          value: selected,
          isExpanded: true,
          isDense: true,
          dropdownColor: colors.surface,
          borderRadius: BorderRadius.circular(14),
          icon: AkarSvgIcon(
            AkarIconName.chevronDown,
            color: colors.textSecondary,
            size: 18,
          ),
          items: BudidayaIkanConditionStatus.values.map((condition) {
            final style = BudidayaIkanUiHelpers.conditionStyle(
              condition,
              colors,
            );
            return DropdownMenuItem<BudidayaIkanConditionStatus>(
              value: condition,
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: style.foreground,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      condition.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) onSelected(value);
          },
        ),
      ),
    );
  }
}

class BudidayaIkanIssueDropdown extends StatelessWidget {
  final List<BudidayaIkanIssueTag> selectedTags;
  final ValueChanged<List<BudidayaIkanIssueTag>> onChanged;
  final bool hasError;

  const BudidayaIkanIssueDropdown({
    super.key,
    required this.selectedTags,
    required this.onChanged,
    this.hasError = false,
  });

  Future<void> _openSheet(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final colors = context.appColors;
    final picked = await showModalBottomSheet<List<BudidayaIkanIssueTag>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _BudidayaIssueMultiSelectSheet(initialTags: selectedTags),
    );
    if (picked != null) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final label = selectedTags.isEmpty
        ? 'Pilih kendala yang ditemukan'
        : selectedTags.map((e) => e.label).join(', ');

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => _openSheet(context),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasError ? colors.error : colors.border,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: selectedTags.isEmpty
                        ? colors.textHint
                        : colors.textPrimary,
                    fontWeight: selectedTags.isEmpty
                        ? FontWeight.w400
                        : FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AkarSvgIcon(
                AkarIconName.chevronDown,
                color: colors.textSecondary,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BudidayaIssueMultiSelectSheet extends StatefulWidget {
  final List<BudidayaIkanIssueTag> initialTags;

  const _BudidayaIssueMultiSelectSheet({required this.initialTags});

  @override
  State<_BudidayaIssueMultiSelectSheet> createState() =>
      _BudidayaIssueMultiSelectSheetState();
}

class _BudidayaIssueMultiSelectSheetState
    extends State<_BudidayaIssueMultiSelectSheet> {
  late final Set<BudidayaIkanIssueTag> _selected = Set<BudidayaIkanIssueTag>.from(
    widget.initialTags,
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Kendala Ditemukan',
                      style: AppTextStyles.titleLarge.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Tutup',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: AkarSvgIcon(
                      AkarIconName.close,
                      color: colors.textPrimary,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.divider),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: BudidayaIkanIssueTag.values.length,
                separatorBuilder: (_, _) => Divider(
                  height: 1,
                  indent: 20,
                  endIndent: 20,
                  color: colors.divider,
                ),
                itemBuilder: (context, index) {
                  final tag = BudidayaIkanIssueTag.values[index];
                  final checked = _selected.contains(tag);
                  return CheckboxListTile(
                    value: checked,
                    activeColor: colors.primary,
                    checkColor: colors.onPrimary,
                    title: Text(
                      tag.label,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                        fontWeight: checked ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    onChanged: (val) {
                      setState(() {
                        if (val == true) {
                          _selected.add(tag);
                        } else {
                          _selected.remove(tag);
                        }
                      });
                    },
                  );
                },
              ),
            ),
            Divider(height: 1, color: colors.divider),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: ElevatedButton(
                onPressed: () {
                  final ordered = BudidayaIkanIssueTag.values
                      .where(_selected.contains)
                      .toList();
                  Navigator.of(context).pop(ordered);
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _selected.isEmpty
                      ? 'Selesai'
                      : 'Pilih (${_selected.length})',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BudidayaIkanUrgencyDropdown extends StatelessWidget {
  final BudidayaIkanUrgencyLevel? selected;
  final ValueChanged<BudidayaIkanUrgencyLevel> onSelected;
  final bool hasError;

  const BudidayaIkanUrgencyDropdown({
    super.key,
    required this.selected,
    required this.onSelected,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return InputDecorator(
      decoration: _dropdownDecoration(colors, hasError: hasError),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<BudidayaIkanUrgencyLevel>(
          value: selected,
          isExpanded: true,
          isDense: true,
          dropdownColor: colors.surface,
          borderRadius: BorderRadius.circular(14),
          hint: Text(
            'Pilih tingkat urgensi',
            style: AppTextStyles.bodyMedium.copyWith(color: colors.textHint),
          ),
          icon: AkarSvgIcon(
            AkarIconName.chevronDown,
            color: colors.textSecondary,
            size: 18,
          ),
          items: BudidayaIkanUrgencyLevel.values.map((level) {
            final style = BudidayaIkanUiHelpers.urgencyStyle(level, colors);
            return DropdownMenuItem<BudidayaIkanUrgencyLevel>(
              value: level,
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: style.foreground,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      level.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) onSelected(value);
          },
        ),
      ),
    );
  }
}

InputDecoration _dropdownDecoration(
  AppColorScheme colors, {
  required bool hasError,
}) {
  return InputDecoration(
    filled: true,
    fillColor: colors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: hasError ? colors.error : colors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: hasError ? colors.error : colors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: hasError ? colors.error : colors.primary),
    ),
  );
}
