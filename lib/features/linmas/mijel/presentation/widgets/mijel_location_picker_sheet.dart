import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_location_entity.dart';
import 'package:akar/features/linmas/mijel/presentation/utils/mijel_formatters.dart';
import 'package:material_ui/material_ui.dart';

class MijelLocationSelection {
  final MijelLocationEntity? selectedLocation;
  final bool isAllSelected;

  const MijelLocationSelection({
    this.selectedLocation,
    this.isAllSelected = false,
  });
}

class MijelLocationPickerSheet extends StatefulWidget {
  final List<MijelLocationEntity> locations;
  final int? selectedLocationId;
  final bool allowAllOption;
  final bool isLoading;

  const MijelLocationPickerSheet({
    super.key,
    required this.locations,
    this.selectedLocationId,
    this.allowAllOption = false,
    this.isLoading = false,
  });

  static Future<MijelLocationSelection?> show(
    BuildContext context, {
    required List<MijelLocationEntity> locations,
    int? selectedLocationId,
    bool allowAllOption = false,
    bool isLoading = false,
  }) {
    final colors = context.appColors;
    return showModalBottomSheet<MijelLocationSelection>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => MijelLocationPickerSheet(
        locations: locations,
        selectedLocationId: selectedLocationId,
        allowAllOption: allowAllOption,
        isLoading: isLoading,
      ),
    );
  }

  @override
  State<MijelLocationPickerSheet> createState() =>
      _MijelLocationPickerSheetState();
}

class _MijelLocationPickerSheetState extends State<MijelLocationPickerSheet> {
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
    final filtered = widget.locations.where((loc) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return loc.name.toLowerCase().contains(q) ||
          loc.address.toLowerCase().contains(q) ||
          loc.villageName.toLowerCase().contains(q);
    }).toList();

    final showAllOption = widget.allowAllOption && _query.isEmpty;
    final totalItems = filtered.length + (showAllOption ? 1 : 0);

    return SafeArea(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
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
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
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
                    child: Text(
                      'Pilih Titik Kumpul Mijel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
                    icon: AkarSvgIcon(
                      AkarIconName.close,
                      color: colors.textSecondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value.trim()),
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari nama titik kumpul atau kelurahan...',
                  hintStyle: AppTextStyles.bodyMedium.copyWith(
                    color: colors.textHint,
                  ),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(12),
                    child: AkarSvgIcon(
                      AkarIconName.search,
                      color: colors.textSecondary,
                      size: 18,
                    ),
                  ),
                  filled: true,
                  fillColor: colors.surfaceVariant,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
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
                    borderSide: BorderSide(color: colors.primary, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (widget.isLoading && widget.locations.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              )
            else if (totalItems == 0)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Titik kumpul tidak ditemukan.',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  itemCount: totalItems,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    if (showAllOption && index == 0) {
                      final isSelected = widget.selectedLocationId == null;
                      return _LocationTile(
                        title: 'Semua Titik Kumpul Mijel',
                        subtitle:
                            'Tampilkan laporan dari seluruh titik kumpul terdaftar',
                        isSelected: isSelected,
                        onTap: () => Navigator.of(context).pop(
                          const MijelLocationSelection(isAllSelected: true),
                        ),
                      );
                    }
                    final loc = filtered[showAllOption ? index - 1 : index];
                    final isSelected = widget.selectedLocationId == loc.id;
                    final distLabel = MijelFormatters.formatDistance(
                      loc.distanceMeters,
                    );
                    return _LocationTile(
                      title: loc.name,
                      subtitle: loc.address,
                      distanceLabel: distLabel.isNotEmpty ? distLabel : null,
                      isSelected: isSelected,
                      onTap: () => Navigator.of(context).pop(
                        MijelLocationSelection(selectedLocation: loc),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LocationTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? distanceLabel;
  final bool isSelected;
  final VoidCallback onTap;

  const _LocationTile({
    required this.title,
    required this.subtitle,
    this.distanceLabel,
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
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? colors.primary : colors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: isSelected
                            ? colors.primaryDark
                            : colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (distanceLabel != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: colors.border),
                      ),
                      child: Text(
                        distanceLabel!,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
