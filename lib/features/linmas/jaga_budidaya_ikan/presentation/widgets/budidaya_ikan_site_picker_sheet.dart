import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_site_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/widgets/budidaya_ikan_ui_helpers.dart';
import 'package:material_ui/material_ui.dart';

class BudidayaIkanSitePickerResult {
  final BudidayaIkanSiteEntity? selectedSite;
  final bool isUnregistered;

  const BudidayaIkanSitePickerResult._({
    this.selectedSite,
    required this.isUnregistered,
  });

  factory BudidayaIkanSitePickerResult.site(BudidayaIkanSiteEntity site) {
    return BudidayaIkanSitePickerResult._(
      selectedSite: site,
      isUnregistered: false,
    );
  }

  const factory BudidayaIkanSitePickerResult.unregistered() =
      BudidayaIkanSitePickerResult._unregistered;

  const BudidayaIkanSitePickerResult._unregistered()
    : selectedSite = null,
      isUnregistered = true;
}

class BudidayaIkanSitePickerSheet extends StatefulWidget {
  final List<BudidayaIkanSiteEntity> sites;
  final int? selectedSiteId;
  final bool isUnregisteredSelected;
  final bool isLoading;

  const BudidayaIkanSitePickerSheet({
    super.key,
    required this.sites,
    this.selectedSiteId,
    this.isUnregisteredSelected = false,
    this.isLoading = false,
  });

  static Future<BudidayaIkanSitePickerResult?> show(
    BuildContext context, {
    required List<BudidayaIkanSiteEntity> sites,
    int? selectedSiteId,
    bool isUnregisteredSelected = false,
    bool isLoading = false,
  }) {
    final colors = context.appColors;
    return showModalBottomSheet<BudidayaIkanSitePickerResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.84,
        child: BudidayaIkanSitePickerSheet(
          sites: sites,
          selectedSiteId: selectedSiteId,
          isUnregisteredSelected: isUnregisteredSelected,
          isLoading: isLoading,
        ),
      ),
    );
  }

  @override
  State<BudidayaIkanSitePickerSheet> createState() =>
      _BudidayaIkanSitePickerSheetState();
}

class _BudidayaIkanSitePickerSheetState
    extends State<BudidayaIkanSitePickerSheet> {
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
    final q = _query.trim().toLowerCase();
    final filtered = widget.sites.where((site) {
      if (q.isEmpty) return true;
      final hay =
          '${site.name} ${site.code} ${site.address} ${site.districtName} ${site.villageName} ${site.defaultFishType?.label ?? ''}'
              .toLowerCase();
      return hay.contains(q);
    }).toList();

    return SafeArea(
      top: false,
      child: Column(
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pilih Lokasi Budidaya',
                        style: AppTextStyles.titleLarge.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Diurutkan berdasarkan jarak terdekat dari posisi Anda',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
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
              decoration: InputDecoration(
                hintText: 'Cari nama kolam, pokdakan, kode, atau kecamatan...',
                hintStyle: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textHint,
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12),
                  child: AkarSvgIcon(
                    AkarIconName.search,
                    color: colors.textSecondary,
                    size: 20,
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
              ),
            ),
          ),
          Expanded(
            child: widget.isLoading && widget.sites.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Tidak ada lokasi budidaya terdaftar yang cocok. Gunakan opsi Lokasi belum terdaftar di bawah.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final site = filtered[index];
                      final isSelected =
                          !widget.isUnregisteredSelected &&
                          widget.selectedSiteId == site.id;
                      final distance = BudidayaIkanUiHelpers.formatDistance(
                        site.distanceMeters,
                      );
                      final subtitleParts = [
                        if (site.code.isNotEmpty) site.code,
                        if (site.defaultFishType != null)
                          site.defaultFishType!.label,
                        if (site.fullRegionLabel.isNotEmpty)
                          site.fullRegionLabel
                        else
                          site.address,
                      ];

                      return Material(
                        color: isSelected
                            ? colors.primaryLight
                            : colors.surfaceVariant,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => Navigator.of(
                            context,
                          ).pop(BudidayaIkanSitePickerResult.site(site)),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? colors.primary
                                    : colors.border,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        site.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.titleMedium
                                            .copyWith(
                                              color: colors.textPrimary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        subtitleParts.join(' · '),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (distance.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.infoLight,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      distance,
                                      style: AppTextStyles.labelSmall.copyWith(
                                        color: colors.info,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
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
              color: colors.warningLight,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => Navigator.of(
                  context,
                ).pop(const BudidayaIkanSitePickerResult.unregistered()),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.warningBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '+ Lokasi belum terdaftar di wilayah ini',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: colors.warningDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Isi nama kolam/pokdakan & wilayah Provinsi–Desa secara manual.',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
