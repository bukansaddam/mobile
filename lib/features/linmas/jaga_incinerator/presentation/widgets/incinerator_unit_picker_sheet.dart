import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_unit_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/widgets/incinerator_ui_helpers.dart';
import 'package:material_ui/material_ui.dart';

class IncineratorUnitPickerResult {
  final IncineratorUnitEntity? selectedUnit;
  final bool isUnregistered;

  const IncineratorUnitPickerResult.unit(IncineratorUnitEntity unit)
    : selectedUnit = unit,
      isUnregistered = false;

  const IncineratorUnitPickerResult.unregistered()
    : selectedUnit = null,
      isUnregistered = true;
}

class IncineratorUnitPickerSheet extends StatefulWidget {
  final List<IncineratorUnitEntity> units;
  final int? selectedUnitId;
  final bool isUnregisteredSelected;
  final bool isLoading;

  const IncineratorUnitPickerSheet({
    super.key,
    required this.units,
    this.selectedUnitId,
    this.isUnregisteredSelected = false,
    this.isLoading = false,
  });

  static Future<IncineratorUnitPickerResult?> show(
    BuildContext context, {
    required List<IncineratorUnitEntity> units,
    int? selectedUnitId,
    bool isUnregisteredSelected = false,
    bool isLoading = false,
  }) {
    final colors = context.appColors;
    return showModalBottomSheet<IncineratorUnitPickerResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => IncineratorUnitPickerSheet(
        units: units,
        selectedUnitId: selectedUnitId,
        isUnregisteredSelected: isUnregisteredSelected,
        isLoading: isLoading,
      ),
    );
  }

  @override
  State<IncineratorUnitPickerSheet> createState() =>
      _IncineratorUnitPickerSheetState();
}

class _IncineratorUnitPickerSheetState
    extends State<IncineratorUnitPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final filtered = widget.units.where((unit) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return unit.name.toLowerCase().contains(q) ||
          unit.code.toLowerCase().contains(q) ||
          unit.address.toLowerCase().contains(q) ||
          unit.villageName.toLowerCase().contains(q) ||
          unit.districtName.toLowerCase().contains(q);
    }).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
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
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: colors.orangeLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: AkarSvgIcon(
                        AkarIconName.jagaIncinerator,
                        style: AkarIconStyle.bold,
                        color: colors.orange,
                        cutoutColor: colors.orangeLight,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Pilih Unit Incinerator',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: colors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Cari nama unit, kode, atau wilayah...',
                    hintStyle: AppTextStyles.bodyMedium.copyWith(
                      color: colors.textHint,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(14),
                      child: AkarSvgIcon(
                        AkarIconName.search,
                        color: colors.textSecondary,
                        size: 20,
                      ),
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            tooltip: 'Hapus pencarian',
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            icon: AkarSvgIcon(
                              AkarIconName.close,
                              color: colors.textSecondary,
                              size: 18,
                            ),
                          )
                        : null,
                    filled: true,
                    fillColor: colors.surfaceElevated,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: colors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: colors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: colors.primaryDark,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              Divider(height: 1, color: colors.divider),
              Flexible(
                child: widget.isLoading && widget.units.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(32),
                        child: CircularProgressIndicator(color: colors.primary),
                      )
                    : filtered.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Unit incinerator tidak ditemukan. Anda dapat melaporkan sebagai unit belum terdaftar di bawah.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final unit = filtered[index];
                          final isSelected =
                              !widget.isUnregisteredSelected &&
                              widget.selectedUnitId == unit.id;
                          final distLabel = IncineratorUiHelpers.formatDistance(
                            unit.distanceMeters,
                          );

                          return Material(
                            color: isSelected
                                ? colors.primaryLight.withValues(alpha: 0.55)
                                : colors.surfaceVariant,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              onTap: () {
                                Navigator.of(
                                  context,
                                ).pop(IncineratorUnitPickerResult.unit(unit));
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isSelected
                                        ? colors.primaryDark
                                        : colors.border,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  unit.name,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppTextStyles
                                                      .titleMedium
                                                      .copyWith(
                                                        color:
                                                            colors.textPrimary,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                ),
                                              ),
                                              if (distLabel.isNotEmpty) ...[
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 3,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: colors.primaryLight,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    distLabel,
                                                    style: AppTextStyles
                                                        .labelSmall
                                                        .copyWith(
                                                          color: colors
                                                              .primaryDark,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          if (unit.code.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              unit.code,
                                              style: AppTextStyles.labelSmall
                                                  .copyWith(
                                                    color: colors.textMuted,
                                                  ),
                                            ),
                                          ],
                                          const SizedBox(height: 4),
                                          Text(
                                            unit.fullRegionLabel.isNotEmpty
                                                ? unit.fullRegionLabel
                                                : unit.address,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyles.bodySmall
                                                .copyWith(
                                                  color: colors.textSecondary,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isSelected) ...[
                                      const SizedBox(width: 8),
                                      AkarSvgIcon(
                                        AkarIconName.checkCircle,
                                        style: AkarIconStyle.bold,
                                        color: colors.primaryDark,
                                        cutoutColor: colors.surface,
                                        size: 22,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              Divider(height: 1, color: colors.divider),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Material(
                  color: widget.isUnregisteredSelected
                      ? colors.warningLight
                      : colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () {
                      Navigator.of(
                        context,
                      ).pop(const IncineratorUnitPickerResult.unregistered());
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: widget.isUnregisteredSelected
                              ? colors.warningDark
                              : colors.borderStrong,
                        ),
                      ),
                      child: Row(
                        children: [
                          AkarSvgIcon(
                            AkarIconName.add,
                            color: colors.warningDark,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Unit belum terdaftar di wilayah ini',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.labelLarge.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Isi nama unit & wilayah secara manual',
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}
