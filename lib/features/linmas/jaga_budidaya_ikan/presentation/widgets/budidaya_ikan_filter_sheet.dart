import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:material_ui/material_ui.dart';

class BudidayaIkanFilterResult {
  final BudidayaIkanReportStatus? status;
  final BudidayaIkanConditionStatus? condition;
  final BudidayaIkanFishType? fishType;
  final String? districtId;
  final String? districtName;

  const BudidayaIkanFilterResult({
    this.status,
    this.condition,
    this.fishType,
    this.districtId,
    this.districtName,
  });
}

class BudidayaIkanFilterSheet extends StatefulWidget {
  final BudidayaIkanReportStatus? initialStatus;
  final BudidayaIkanConditionStatus? initialCondition;
  final BudidayaIkanFishType? initialFishType;
  final String? initialDistrictId;
  final Map<String, String> availableDistricts;

  const BudidayaIkanFilterSheet({
    super.key,
    this.initialStatus,
    this.initialCondition,
    this.initialFishType,
    this.initialDistrictId,
    this.availableDistricts = const {},
  });

  static Future<BudidayaIkanFilterResult?> show(
    BuildContext context, {
    BudidayaIkanReportStatus? initialStatus,
    BudidayaIkanConditionStatus? initialCondition,
    BudidayaIkanFishType? initialFishType,
    String? initialDistrictId,
    Map<String, String> availableDistricts = const {},
  }) {
    final colors = context.appColors;
    return showModalBottomSheet<BudidayaIkanFilterResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BudidayaIkanFilterSheet(
        initialStatus: initialStatus,
        initialCondition: initialCondition,
        initialFishType: initialFishType,
        initialDistrictId: initialDistrictId,
        availableDistricts: availableDistricts,
      ),
    );
  }

  @override
  State<BudidayaIkanFilterSheet> createState() =>
      _BudidayaIkanFilterSheetState();
}

class _BudidayaIkanFilterSheetState extends State<BudidayaIkanFilterSheet> {
  static const List<BudidayaIkanReportStatus> _filterableStatuses = [
    BudidayaIkanReportStatus.pending,
    BudidayaIkanReportStatus.verified,
    BudidayaIkanReportStatus.inProgress,
    BudidayaIkanReportStatus.completed,
    BudidayaIkanReportStatus.rejected,
  ];

  BudidayaIkanConditionStatus? _selectedCondition;
  BudidayaIkanReportStatus? _selectedStatus;
  BudidayaIkanFishType? _selectedFishType;
  String? _selectedDistrictId;

  @override
  void initState() {
    super.initState();
    _selectedCondition = widget.initialCondition;
    _selectedStatus = widget.initialStatus;
    _selectedFishType = widget.initialFishType;
    _selectedDistrictId = widget.initialDistrictId;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Kondisi Kolam Budidaya',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: BudidayaIkanConditionStatus.values.map((cond) {
                        return _buildFilterChip(
                          colors: colors,
                          label: cond.shortLabel,
                          selected: _selectedCondition == cond,
                          onSelected: (v) {
                            setState(() {
                              _selectedCondition = v ? cond : null;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Status Verifikasi',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _filterableStatuses.map((status) {
                        return _buildFilterChip(
                          colors: colors,
                          label: status.label,
                          selected: _selectedStatus == status,
                          onSelected: (v) {
                            setState(() {
                              _selectedStatus = v ? status : null;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Jenis Ikan / Komoditas',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: BudidayaIkanFishType.values.map((fish) {
                        return _buildFilterChip(
                          colors: colors,
                          label: fish.label,
                          selected: _selectedFishType == fish,
                          onSelected: (v) {
                            setState(() {
                              _selectedFishType = v ? fish : null;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    if (widget.availableDistricts.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Wilayah Kecamatan',
                        style: AppTextStyles.labelLarge.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: widget.availableDistricts.entries.map((entry) {
                          return _buildFilterChip(
                            colors: colors,
                            label: entry.value,
                            selected: _selectedDistrictId == entry.key,
                            onSelected: (v) {
                              setState(() {
                                _selectedDistrictId = v ? entry.key : null;
                              });
                            },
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
                        Navigator.of(
                          context,
                        ).pop(const BudidayaIkanFilterResult());
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: colors.textPrimary,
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
                          BudidayaIkanFilterResult(
                            status: _selectedStatus,
                            condition: _selectedCondition,
                            fishType: _selectedFishType,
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
                      child: const Text('Terapkan'),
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

  Widget _buildFilterChip({
    required AppColorScheme colors,
    required String label,
    required bool selected,
    required ValueChanged<bool> onSelected,
  }) {
    return FilterChip(
      label: Text(
        label,
        style: AppTextStyles.labelMedium.copyWith(
          color: selected ? colors.primaryDark : colors.textPrimary,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      selected: selected,
      onSelected: onSelected,
      selectedColor: colors.primaryLight,
      backgroundColor: colors.surfaceVariant,
      checkmarkColor: colors.primaryDark,
      side: BorderSide(color: selected ? colors.primary : colors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
