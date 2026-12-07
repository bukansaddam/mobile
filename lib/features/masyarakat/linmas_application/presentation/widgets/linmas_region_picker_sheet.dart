import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_region_entity.dart';
import 'package:material_ui/material_ui.dart';

class LinmasRegionPickerSheet extends StatefulWidget {
  final String title;
  final List<JagaTanahRegionEntity> items;
  final JagaTanahRegionEntity? selected;
  final bool isLoading;

  const LinmasRegionPickerSheet({
    super.key,
    required this.title,
    required this.items,
    this.selected,
    this.isLoading = false,
  });

  static Future<JagaTanahRegionEntity?> show(
    BuildContext context, {
    required String title,
    required List<JagaTanahRegionEntity> items,
    JagaTanahRegionEntity? selected,
    bool isLoading = false,
  }) {
    final colors = context.appColors;
    return showModalBottomSheet<JagaTanahRegionEntity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => LinmasRegionPickerSheet(
        title: title,
        items: items,
        selected: selected,
        isLoading: isLoading,
      ),
    );
  }

  @override
  State<LinmasRegionPickerSheet> createState() =>
      _LinmasRegionPickerSheetState();
}

class _LinmasRegionPickerSheetState extends State<LinmasRegionPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  late List<JagaTanahRegionEntity> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = List.of(widget.items);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilter(String query) {
    final q = query.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filtered = List.of(widget.items);
      } else {
        _filtered = widget.items
            .where((item) => item.name.toLowerCase().contains(q))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: viewInsets),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 38,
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
                    Expanded(
                      child: Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: IconButton(
                        tooltip: 'Tutup',
                        icon: AkarSvgIcon(
                          AkarIconName.close,
                          color: colors.textMuted,
                          size: 24,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: TextField(
                  controller: _searchController,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  onChanged: _applyFilter,
                  decoration: InputDecoration(
                    hintText: 'Cari wilayah...',
                    hintStyle: TextStyle(color: colors.textHint, fontSize: 14),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(14),
                      child: AkarSvgIcon(
                        AkarIconName.search,
                        color: colors.primary,
                        size: 20,
                      ),
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Bersihkan',
                            icon: AkarSvgIcon(
                              AkarIconName.close,
                              color: colors.textHint,
                              size: 20,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              _applyFilter('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: colors.surfaceElevated,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Divider(height: 1, color: colors.divider),
              Expanded(
                child: widget.isLoading
                    ? Center(
                        child: CircularProgressIndicator(color: colors.primary),
                      )
                    : _filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Wilayah tidak ditemukan',
                            style: TextStyle(
                              color: colors.textMuted,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        itemCount: _filtered.length,
                        separatorBuilder: (_, _) =>
                            Divider(height: 1, color: colors.divider),
                        itemBuilder: (context, index) {
                          final item = _filtered[index];
                          final isSelected = widget.selected?.id == item.id;
                          return Material(
                            color: isSelected
                                ? colors.primaryLight
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            child: ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              title: Text(
                                item.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? colors.primaryDark
                                      : colors.textPrimary,
                                ),
                              ),
                              trailing: isSelected
                                  ? AkarSvgIcon(
                                      AkarIconName.checkCircle,
                                      style: AkarIconStyle.bold,
                                      color: colors.primary,
                                      cutoutColor: colors.primaryLight,
                                      size: 22,
                                    )
                                  : null,
                              onTap: () => Navigator.pop(context, item),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
