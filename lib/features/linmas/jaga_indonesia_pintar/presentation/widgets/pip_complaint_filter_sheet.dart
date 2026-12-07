import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom sheet filter Status & Kategori Pengaduan PIP mengikuti pola [LaporanInsidentilFilterSheet].
class PipComplaintFilterSheet extends StatefulWidget {
  final PipComplaintStatus? initialStatus;
  final PipComplaintCategory? initialCategory;
  final void Function(
    PipComplaintStatus? status,
    PipComplaintCategory? category,
  )
  onApply;

  const PipComplaintFilterSheet({
    super.key,
    this.initialStatus,
    this.initialCategory,
    required this.onApply,
  });

  @override
  State<PipComplaintFilterSheet> createState() =>
      _PipComplaintFilterSheetState();
}

class _PipComplaintFilterSheetState extends State<PipComplaintFilterSheet> {
  late PipComplaintStatus? _selectedStatus;
  late PipComplaintCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
    _selectedCategory = widget.initialCategory;
  }

  Widget _buildChip({
    required AppColorScheme colors,
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      selectedColor: colors.primaryLight,
      backgroundColor: colors.surfaceVariant,
      side: BorderSide(
        color: selected ? colors.primaryDark : colors.borderStrong,
      ),
      labelStyle: AppTextStyles.labelMedium.copyWith(
        color: selected ? colors.primaryDark : colors.textPrimary,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      onSelected: (_) => onSelected(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasSelection = _selectedStatus != null || _selectedCategory != null;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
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
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Filter Pengaduan',
                      style: AppTextStyles.titleLarge.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  if (hasSelection)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedStatus = null;
                          _selectedCategory = null;
                        });
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: colors.error,
                        minimumSize: const Size(48, 44),
                      ),
                      child: const Text('Reset Filter'),
                    ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Tutup',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: Icon(Icons.close_rounded, color: colors.textPrimary),
                  ),
                ],
              ),
              Divider(height: 16, color: colors.divider),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status Pengaduan',
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildChip(
                            colors: colors,
                            label: 'Semua Status',
                            selected: _selectedStatus == null,
                            onSelected: () =>
                                setState(() => _selectedStatus = null),
                          ),
                          ...PipComplaintStatus.values.map((status) {
                            final isSelected = _selectedStatus == status;
                            return _buildChip(
                              colors: colors,
                              label: status.label,
                              selected: isSelected,
                              onSelected: () => setState(
                                () => _selectedStatus = isSelected
                                    ? null
                                    : status,
                              ),
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Kategori Pengaduan',
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _buildChip(
                            colors: colors,
                            label: 'Semua Kategori',
                            selected: _selectedCategory == null,
                            onSelected: () =>
                                setState(() => _selectedCategory = null),
                          ),
                          ...PipComplaintCategory.values.map((category) {
                            final isSelected = _selectedCategory == category;
                            return _buildChip(
                              colors: colors,
                              label: category.label,
                              selected: isSelected,
                              onSelected: () => setState(
                                () => _selectedCategory = isSelected
                                    ? null
                                    : category,
                              ),
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  widget.onApply(_selectedStatus, _selectedCategory);
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: AppTextStyles.button,
                ),
                child: const Text('Terapkan Filter'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
