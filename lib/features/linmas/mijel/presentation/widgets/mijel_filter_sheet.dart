import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_location_entity.dart';
import 'package:akar/features/linmas/mijel/presentation/widgets/mijel_location_picker_sheet.dart';
import 'package:material_ui/material_ui.dart';

class MijelFilterResult {
  final MijelSortBy sortBy;
  final MijelSortDirection sortDirection;
  final int? locationId;
  final String? locationName;

  const MijelFilterResult({
    required this.sortBy,
    required this.sortDirection,
    this.locationId,
    this.locationName,
  });
}

class MijelFilterSheet extends StatefulWidget {
  final MijelSortBy initialSortBy;
  final MijelSortDirection initialSortDirection;
  final int? initialLocationId;
  final String? initialLocationName;
  final List<MijelLocationEntity> locations;
  final bool isLoadingLocations;

  const MijelFilterSheet({
    super.key,
    required this.initialSortBy,
    required this.initialSortDirection,
    this.initialLocationId,
    this.initialLocationName,
    required this.locations,
    this.isLoadingLocations = false,
  });

  static Future<MijelFilterResult?> show(
    BuildContext context, {
    required MijelSortBy initialSortBy,
    required MijelSortDirection initialSortDirection,
    int? initialLocationId,
    String? initialLocationName,
    required List<MijelLocationEntity> locations,
    bool isLoadingLocations = false,
  }) {
    final colors = context.appColors;
    return showModalBottomSheet<MijelFilterResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => MijelFilterSheet(
        initialSortBy: initialSortBy,
        initialSortDirection: initialSortDirection,
        initialLocationId: initialLocationId,
        initialLocationName: initialLocationName,
        locations: locations,
        isLoadingLocations: isLoadingLocations,
      ),
    );
  }

  @override
  State<MijelFilterSheet> createState() => _MijelFilterSheetState();
}

class _MijelFilterSheetState extends State<MijelFilterSheet> {
  late MijelSortBy _sortBy;
  late MijelSortDirection _sortDirection;
  int? _locationId;
  String? _locationName;

  @override
  void initState() {
    super.initState();
    _sortBy = widget.initialSortBy;
    _sortDirection = widget.initialSortDirection;
    _locationId = widget.initialLocationId;
    _locationName = widget.initialLocationName;
  }

  Future<void> _pickLocation() async {
    final selection = await MijelLocationPickerSheet.show(
      context,
      locations: widget.locations,
      selectedLocationId: _locationId,
      allowAllOption: true,
      isLoading: widget.isLoadingLocations,
    );
    if (!mounted || selection == null) return;
    setState(() {
      _locationId = selection.selectedLocation?.id;
      _locationName = selection.selectedLocation?.name;
    });
  }

  void _reset() {
    Navigator.of(context).pop(
      const MijelFilterResult(
        sortBy: MijelSortBy.date,
        sortDirection: MijelSortDirection.desc,
      ),
    );
  }

  void _apply() {
    Navigator.of(context).pop(
      MijelFilterResult(
        sortBy: _sortBy,
        sortDirection: _sortDirection,
        locationId: _locationId,
        locationName: _locationName,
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
                      'Filter & Urutkan Mijel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.headlineSmall.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _reset,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    child: Text(
                      'Reset Filter',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: colors.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                'Sesuaikan kriteria pengurutan dan titik kumpul setoran',
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Kriteria Pengurutan',
                style: AppTextStyles.titleMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MijelSortBy.values.map((option) {
                  final selected = _sortBy == option;
                  return ChoiceChip(
                    label: Text(option.label),
                    selected: selected,
                    onSelected: (_) => setState(() => _sortBy = option),
                    selectedColor: colors.primaryLight,
                    backgroundColor: colors.surfaceVariant,
                    labelStyle: AppTextStyles.labelMedium.copyWith(
                      color: selected ? colors.primaryDark : colors.textPrimary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: selected ? colors.primary : colors.border,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text(
                'Arah Pengurutan',
                style: AppTextStyles.titleMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MijelSortDirection.values.map((dir) {
                  final selected = _sortDirection == dir;
                  return ChoiceChip(
                    label: Text(dir.label),
                    selected: selected,
                    onSelected: (_) => setState(() => _sortDirection = dir),
                    selectedColor: colors.primaryLight,
                    backgroundColor: colors.surfaceVariant,
                    labelStyle: AppTextStyles.labelMedium.copyWith(
                      color: selected ? colors.primaryDark : colors.textPrimary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: selected ? colors.primary : colors.border,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text(
                'Titik Kumpul Mijel',
                style: AppTextStyles.titleMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Material(
                color: colors.surfaceVariant,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: _pickLocation,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: colors.earth.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: AkarSvgIcon(
                            AkarIconName.jerrycan,
                            style: AkarIconStyle.bulk,
                            color: colors.earth,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _locationName ?? 'Semua Titik Kumpul Mijel',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleMedium.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Ketuk untuk mengubah titik kumpul mijel',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AkarSvgIcon(
                          AkarIconName.chevronRight,
                          color: colors.textSecondary,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _apply,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Terapkan Filter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
