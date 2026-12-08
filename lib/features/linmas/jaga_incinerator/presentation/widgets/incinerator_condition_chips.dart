import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/widgets/incinerator_ui_helpers.dart';
import 'package:material_ui/material_ui.dart';

class IncineratorConditionDropdown extends StatelessWidget {
  final IncineratorConditionStatus selected;
  final ValueChanged<IncineratorConditionStatus> onSelected;

  const IncineratorConditionDropdown({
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
        child: DropdownButton<IncineratorConditionStatus>(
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
          items: IncineratorConditionStatus.values.map((condition) {
            final style = IncineratorUiHelpers.conditionStyle(
              condition,
              colors,
            );
            return DropdownMenuItem<IncineratorConditionStatus>(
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

class IncineratorIssueDropdown extends StatelessWidget {
  final List<IncineratorIssueTag> selectedTags;
  final ValueChanged<List<IncineratorIssueTag>> onChanged;
  final bool hasError;

  const IncineratorIssueDropdown({
    super.key,
    required this.selectedTags,
    required this.onChanged,
    this.hasError = false,
  });

  Future<void> _openSheet(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final colors = context.appColors;
    final picked = await showModalBottomSheet<List<IncineratorIssueTag>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _IssueMultiSelectSheet(initialTags: selectedTags),
    );
    if (picked != null) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final label = selectedTags.isEmpty
        ? 'Pilih komponen / kendala'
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

class _IssueMultiSelectSheet extends StatefulWidget {
  final List<IncineratorIssueTag> initialTags;

  const _IssueMultiSelectSheet({required this.initialTags});

  @override
  State<_IssueMultiSelectSheet> createState() => _IssueMultiSelectSheetState();
}

class _IssueMultiSelectSheetState extends State<_IssueMultiSelectSheet> {
  late final List<IncineratorIssueTag> _selected;

  @override
  void initState() {
    super.initState();
    _selected = List<IncineratorIssueTag>.from(widget.initialTags);
  }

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
                      'Pilih Komponen / Kendala',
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
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: IncineratorIssueTag.values.length,
                itemBuilder: (context, index) {
                  final tag = IncineratorIssueTag.values[index];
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
                    onChanged: (v) {
                      setState(() {
                        if (v == true) {
                          if (!_selected.contains(tag)) _selected.add(tag);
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
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(_selected),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Selesai'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class IncineratorUrgencyDropdown extends StatelessWidget {
  final IncineratorUrgencyLevel? selected;
  final ValueChanged<IncineratorUrgencyLevel> onSelected;
  final bool hasError;

  const IncineratorUrgencyDropdown({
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
        child: DropdownButton<IncineratorUrgencyLevel>(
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
          items: IncineratorUrgencyLevel.values.map((level) {
            final style = IncineratorUiHelpers.urgencyStyle(level, colors);
            return DropdownMenuItem<IncineratorUrgencyLevel>(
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
      borderSide: BorderSide(
        color: hasError ? colors.error : colors.primaryDark,
        width: 1.5,
      ),
    ),
  );
}
