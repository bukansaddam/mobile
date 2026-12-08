import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';
import 'package:material_ui/material_ui.dart';

class BansosFilterResult {
  final BansosReceiptStatus? statusFilter;
  final String sortBy;

  const BansosFilterResult({
    this.statusFilter,
    this.sortBy = 'latest',
  });
}

class BansosFilterSheet extends StatefulWidget {
  final BansosReceiptStatus? initialStatus;
  final String initialSortBy;

  const BansosFilterSheet({
    super.key,
    this.initialStatus,
    this.initialSortBy = 'latest',
  });

  static Future<BansosFilterResult?> show(
    BuildContext context, {
    BansosReceiptStatus? initialStatus,
    String initialSortBy = 'latest',
  }) {
    return showModalBottomSheet<BansosFilterResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.appColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BansosFilterSheet(
        initialStatus: initialStatus,
        initialSortBy: initialSortBy,
      ),
    );
  }

  @override
  State<BansosFilterSheet> createState() => _BansosFilterSheetState();
}

class _BansosFilterSheetState extends State<BansosFilterSheet> {
  late BansosReceiptStatus? _selectedStatus;
  late String _selectedSort;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
    _selectedSort = widget.initialSortBy;
  }

  static const List<BansosReceiptStatus> _filterableStatuses = [
    BansosReceiptStatus.notReported,
    BansosReceiptStatus.pending,
    BansosReceiptStatus.verified,
    BansosReceiptStatus.rejected,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    'Filter & Urutkan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedStatus = null;
                      _selectedSort = 'latest';
                    });
                  },
                  child: Text(
                    'Reset',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Status Laporan',
              style: AppTextStyles.titleMedium.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FilterChipItem(
                  label: 'Semua',
                  selected: _selectedStatus == null,
                  onTap: () => setState(() => _selectedStatus = null),
                ),
                ..._filterableStatuses.map(
                  (status) => _FilterChipItem(
                    label: status.label,
                    selected: _selectedStatus == status,
                    onTap: () => setState(() => _selectedStatus = status),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Urutkan Berdasarkan',
              style: AppTextStyles.titleMedium.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FilterChipItem(
                  label: 'Terbaru',
                  selected: _selectedSort == 'latest',
                  onTap: () => setState(() => _selectedSort = 'latest'),
                ),
                _FilterChipItem(
                  label: 'Batas Waktu',
                  selected: _selectedSort == 'deadline',
                  onTap: () => setState(() => _selectedSort = 'deadline'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(
                  BansosFilterResult(
                    statusFilter: _selectedStatus,
                    sortBy: _selectedSort,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Terapkan',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? colors.primary : colors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? colors.primary : colors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            color: selected ? colors.onPrimary : colors.textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
