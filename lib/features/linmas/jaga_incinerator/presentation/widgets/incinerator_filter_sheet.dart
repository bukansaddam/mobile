import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:material_ui/material_ui.dart';

class IncineratorFilterResult {
  final IncineratorReportStatus? status;
  final IncineratorConditionStatus? condition;
  final String? districtId;
  final String? districtName;

  const IncineratorFilterResult({
    this.status,
    this.condition,
    this.districtId,
    this.districtName,
  });
}

class IncineratorFilterSheet extends StatefulWidget {
  final IncineratorReportStatus? initialStatus;
  final IncineratorConditionStatus? initialCondition;
  final String? initialDistrictId;
  final Map<String, String> availableDistricts;

  const IncineratorFilterSheet({
    super.key,
    this.initialStatus,
    this.initialCondition,
    this.initialDistrictId,
    this.availableDistricts = const {},
  });

  static Future<IncineratorFilterResult?> show(
    BuildContext context, {
    IncineratorReportStatus? initialStatus,
    IncineratorConditionStatus? initialCondition,
    String? initialDistrictId,
    Map<String, String> availableDistricts = const {},
  }) {
    final colors = context.appColors;
    return showModalBottomSheet<IncineratorFilterResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => IncineratorFilterSheet(
        initialStatus: initialStatus,
        initialCondition: initialCondition,
        initialDistrictId: initialDistrictId,
        availableDistricts: availableDistricts,
      ),
    );
  }

  @override
  State<IncineratorFilterSheet> createState() => _IncineratorFilterSheetState();
}

class _IncineratorFilterSheetState extends State<IncineratorFilterSheet> {
  static const List<IncineratorReportStatus> _filterableStatuses = [
    IncineratorReportStatus.pending,
    IncineratorReportStatus.verified,
    IncineratorReportStatus.inProgress,
    IncineratorReportStatus.completed,
    IncineratorReportStatus.rejected,
  ];

  IncineratorConditionStatus? _selectedCondition;
  IncineratorReportStatus? _selectedStatus;
  String? _selectedDistrictId;

  @override
  void initState() {
    super.initState();
    _selectedCondition = widget.initialCondition;
    _selectedStatus = widget.initialStatus;
    _selectedDistrictId = widget.initialDistrictId;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.82,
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
                      'Filter Laporan',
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kondisi Unit',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: IncineratorConditionStatus.values.map((cond) {
                        final selected = _selectedCondition == cond;
                        return FilterChip(
                          label: Text(cond.shortLabel),
                          selected: selected,
                          onSelected: (v) {
                            setState(() {
                              _selectedCondition = v ? cond : null;
                            });
                          },
                          selectedColor: colors.primaryLight,
                          checkmarkColor: colors.primaryDark,
                          backgroundColor: colors.surfaceVariant,
                          side: BorderSide(
                            color: selected
                                ? colors.primaryDark
                                : colors.border,
                          ),
                          labelStyle: AppTextStyles.labelMedium.copyWith(
                            color: selected
                                ? colors.primaryDark
                                : colors.textSecondary,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Status Verifikasi',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _filterableStatuses.map((status) {
                        final selected = _selectedStatus == status;
                        return FilterChip(
                          label: Text(status.label),
                          selected: selected,
                          onSelected: (v) {
                            setState(() {
                              _selectedStatus = v ? status : null;
                            });
                          },
                          selectedColor: colors.primaryLight,
                          checkmarkColor: colors.primaryDark,
                          backgroundColor: colors.surfaceVariant,
                          side: BorderSide(
                            color: selected
                                ? colors.primaryDark
                                : colors.border,
                          ),
                          labelStyle: AppTextStyles.labelMedium.copyWith(
                            color: selected
                                ? colors.primaryDark
                                : colors.textSecondary,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        );
                      }).toList(),
                    ),
                    if (widget.availableDistricts.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(
                        'Kecamatan',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: widget.availableDistricts.entries.map((entry) {
                          final selected = _selectedDistrictId == entry.key;
                          return FilterChip(
                            label: Text(entry.value),
                            selected: selected,
                            onSelected: (v) {
                              setState(() {
                                _selectedDistrictId = v ? entry.key : null;
                              });
                            },
                            selectedColor: colors.primaryLight,
                            checkmarkColor: colors.primaryDark,
                            backgroundColor: colors.surfaceVariant,
                            side: BorderSide(
                              color: selected
                                  ? colors.primaryDark
                                  : colors.border,
                            ),
                            labelStyle: AppTextStyles.labelMedium.copyWith(
                              color: selected
                                  ? colors.primaryDark
                                  : colors.textSecondary,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: colors.divider),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop(const IncineratorFilterResult());
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: colors.textSecondary,
                        side: BorderSide(color: colors.borderStrong),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(
                          IncineratorFilterResult(
                            status: _selectedStatus,
                            condition: _selectedCondition,
                            districtId: _selectedDistrictId,
                            districtName: _selectedDistrictId != null
                                ? widget.availableDistricts[_selectedDistrictId]
                                : null,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Terapkan Filter'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
