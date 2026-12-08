import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_dialogs.dart';
import 'package:akar/features/linmas/mijel/presentation/bloc/mijel_bloc/mijel_bloc.dart';
import 'package:akar/features/linmas/mijel/presentation/utils/mijel_formatters.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

enum MijelAnalisisTimeframe { mingguan, bulanan, total }

class MijelAnalisisCard extends StatefulWidget {
  const MijelAnalisisCard({super.key});

  @override
  State<MijelAnalisisCard> createState() => _MijelAnalisisCardState();
}

class _MijelAnalisisCardState extends State<MijelAnalisisCard> {
  MijelAnalisisTimeframe _selectedTimeframe = MijelAnalisisTimeframe.mingguan;
  DateTimeRange? _selectedWeekRange;
  DateTime? _selectedMonth;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fetchForCurrentTimeframe();
    });
  }

  void _fetchForCurrentTimeframe() {
    final now = DateTime.now();
    DateTime? dateFrom;
    DateTime? dateTo;

    switch (_selectedTimeframe) {
      case MijelAnalisisTimeframe.mingguan:
        if (_selectedWeekRange != null) {
          dateFrom = _selectedWeekRange!.start;
          dateTo = _selectedWeekRange!.end;
        } else {
          dateFrom = now.subtract(const Duration(days: 6));
          dateTo = now;
        }
        break;
      case MijelAnalisisTimeframe.bulanan:
        final month = _selectedMonth ?? now;
        dateFrom = DateTime(month.year, month.month, 1);
        dateTo = DateTime(month.year, month.month + 1, 0);
        break;
      case MijelAnalisisTimeframe.total:
        dateFrom = null;
        dateTo = null;
        break;
    }

    context.read<MijelBloc>().add(
      FetchMijelAnalisisEvent(dateFrom: dateFrom, dateTo: dateTo),
    );
  }

  Future<void> _selectWeekRange() async {
    final now = DateTime.now();
    final initialRange =
        _selectedWeekRange ??
        DateTimeRange(start: now.subtract(const Duration(days: 6)), end: now);

    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: initialRange,
      firstDate: DateTime(2020),
      lastDate: now,
      helpText: 'Pilih Rentang Mingguan',
      cancelText: 'BATAL',
      confirmText: 'TERAPKAN',
      saveText: 'SIMPAN',
      builder: (context, child) {
        final colors = context.appColors;
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: colors.primary,
              onPrimary: colors.onPrimary,
              surface: colors.surface,
              onSurface: colors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (!mounted || picked == null) return;
    setState(() {
      _selectedWeekRange = picked;
      _selectedTimeframe = MijelAnalisisTimeframe.mingguan;
    });
    _fetchForCurrentTimeframe();
  }

  Future<void> _showMonthYearPicker() async {
    final now = DateTime.now();
    var tempYear = (_selectedMonth ?? now).year;
    final tempMonth = (_selectedMonth ?? now).month;

    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final result = await AppDialogs.showCustom<DateTime>(
      context,
      padding: const EdgeInsets.all(20),
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            final colors = dialogContext.appColors;
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: AkarSvgIcon(
                          AkarIconName.arrowBack,
                          color: colors.textPrimary,
                          size: 20,
                        ),
                        onPressed: tempYear > 2020
                            ? () => setDialogState(() => tempYear--)
                            : null,
                      ),
                      Text(
                        '$tempYear',
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                      IconButton(
                        icon: AkarSvgIcon(
                          AkarIconName.chevronRight,
                          color: colors.textPrimary,
                          size: 20,
                        ),
                        onPressed: tempYear < now.year
                            ? () => setDialogState(() => tempYear++)
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 2.2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemCount: 12,
                    itemBuilder: (context, index) {
                      final monthNumber = index + 1;
                      final isSelected =
                          monthNumber == tempMonth &&
                          tempYear == (_selectedMonth ?? now).year;
                      final isFuture =
                          tempYear > now.year ||
                          (tempYear == now.year && monthNumber > now.month);

                      return InkWell(
                        onTap: isFuture
                            ? null
                            : () => Navigator.pop(
                                dialogContext,
                                DateTime(tempYear, monthNumber),
                              ),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? colors.primary
                                : (isFuture
                                      ? colors.surfaceElevated
                                      : colors.surfaceVariant),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? colors.primary
                                  : colors.border,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            months[index],
                            style: AppTextStyles.bodySmall.copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isSelected
                                  ? colors.onPrimary
                                  : (isFuture
                                        ? colors.textHint
                                        : colors.textPrimary),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colors.secondary,
                        side: BorderSide(color: colors.borderStrong, width: 1.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Batal'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (!mounted || result == null) return;
    setState(() {
      _selectedMonth = result;
      _selectedTimeframe = MijelAnalisisTimeframe.bulanan;
    });
    _fetchForCurrentTimeframe();
  }

  String _getPeriodSubtitle() {
    final now = DateTime.now();
    switch (_selectedTimeframe) {
      case MijelAnalisisTimeframe.mingguan:
        final start =
            _selectedWeekRange?.start ?? now.subtract(const Duration(days: 6));
        final end = _selectedWeekRange?.end ?? now;
        final startStr = DateFormat('dd MMM', 'id_ID').format(start);
        final endStr = DateFormat('dd MMM yyyy', 'id_ID').format(end);
        return 'Periode: $startStr - $endStr';
      case MijelAnalisisTimeframe.bulanan:
        final month = _selectedMonth ?? now;
        final monthStr = DateFormat('MMMM yyyy', 'id_ID').format(month);
        return 'Periode: $monthStr';
      case MijelAnalisisTimeframe.total:
        return 'Periode: Semua Waktu';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return BlocBuilder<MijelBloc, MijelState>(
      buildWhen: (prev, curr) =>
          prev.analisisSummary != curr.analisisSummary ||
          prev.isLoadingAnalisis != curr.isLoadingAnalisis,
      builder: (context, state) {
        final summary = state.analisisSummary;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.border),
            boxShadow: [
              BoxShadow(
                color: colors.shadow,
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Analisis Mijel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (state.isLoadingAnalisis)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: MijelAnalisisTimeframe.values.map((tf) {
                    final selected = _selectedTimeframe == tf;
                    final label = switch (tf) {
                      MijelAnalisisTimeframe.mingguan => 'Mingguan',
                      MijelAnalisisTimeframe.bulanan => 'Bulanan',
                      MijelAnalisisTimeframe.total => 'Total',
                    };
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (_selectedTimeframe == tf) return;
                          setState(() => _selectedTimeframe = tf);
                          _fetchForCurrentTimeframe();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? colors.surface
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: selected
                                ? [
                                    BoxShadow(
                                      color: colors.shadow,
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ]
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelMedium.copyWith(
                              color: selected
                                  ? colors.primaryDark
                                  : colors.textSecondary,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _getPeriodSubtitle(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (_selectedTimeframe != MijelAnalisisTimeframe.total) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: _selectedTimeframe == MijelAnalisisTimeframe.mingguan
                          ? _selectWeekRange
                          : _showMonthYearPicker,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Text(
                          'Ubah',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: colors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _AnalisisMetricTile(
                      title: 'Jumlah Laporan',
                      value: '${summary.totalDeposits} Laporan',
                      valueColor: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AnalisisMetricTile(
                      title: 'Total Volume',
                      value: MijelFormatters.formatVolume(
                        summary.totalVolumeLiter,
                      ),
                      valueColor: colors.earth,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AnalisisMetricTile(
                      title: 'Total Nilai',
                      value: MijelFormatters.formatRupiah(summary.totalValue),
                      valueColor: colors.primaryDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AnalisisMetricTile extends StatelessWidget {
  final String title;
  final String value;
  final Color valueColor;

  const _AnalisisMetricTile({
    required this.title,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelLarge.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
