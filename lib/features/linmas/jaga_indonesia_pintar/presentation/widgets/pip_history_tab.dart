import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:material_ui/material_ui.dart';

class PipHistoryTab extends StatefulWidget {
  final PipAssistanceRecord record;
  final VoidCallback onContinueToForm;
  final VoidCallback onViewStatus;

  const PipHistoryTab({
    super.key,
    required this.record,
    required this.onContinueToForm,
    required this.onViewStatus,
  });

  @override
  State<PipHistoryTab> createState() => _PipHistoryTabState();
}

class _PipHistoryTabState extends State<PipHistoryTab> {
  static const String _allYears = 'Semua Tahun Ajaran';
  String _selectedYear = _allYears;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final disbursements = widget.record.disbursements;

    if (disbursements.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        child: _buildEmptyState(colors),
      );
    }

    final years = <String>[
      _allYears,
      ...disbursements.map((e) => e.academicYear).toSet(),
    ];
    final effectiveYear = years.contains(_selectedYear)
        ? _selectedYear
        : _allYears;
    final filtered = effectiveYear == _allYears
        ? disbursements
        : disbursements
              .where((e) => e.academicYear == effectiveYear)
              .toList(growable: false);

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      itemCount: filtered.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        if (index == 0) {
          return _buildYearFilterBar(colors, years, effectiveYear);
        }
        return _buildDisbursementCard(colors, filtered[index - 1]);
      },
    );
  }

  Widget _buildEmptyState(AppColorScheme colors) {
    final needsData = widget.record.stage == PipStage.pendingStudentData;
    final amountLabel = PipAssistanceRecord.formatRupiah(
      widget.record.semesterAmountRupiah,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: AkarSvgIcon(
              AkarIconName.riwayat,
              style: AkarIconStyle.bulk,
              size: 28,
              color: colors.primaryDark,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Belum Ada Riwayat Penyaluran',
            textAlign: TextAlign.center,
            style: AppTextStyles.titleMedium.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            needsData
                ? 'Lengkapi data anak dan dokumen wajib terlebih dahulu agar proses penerbitan Surat Keputusan dan penyaluran $amountLabel per semester dapat dimulai.'
                : 'Riwayat penyaluran akan tercatat otomatis setelah Surat Keputusan (SK) terbit dan pencairan $amountLabel per semester mulai diproses.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: needsData
                ? ElevatedButton(
                    onPressed: widget.onContinueToForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Lanjutkan Isi Data',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  )
                : OutlinedButton(
                    onPressed: widget.onViewStatus,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.primaryDark,
                      side: BorderSide(color: colors.primaryBorder, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Lihat Progres Status',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildYearFilterBar(
    AppColorScheme colors,
    List<String> years,
    String currentYear,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          AkarSvgIcon(
            AkarIconName.calendar,
            style: AkarIconStyle.outline,
            size: 18,
            color: colors.primaryDark,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: currentYear,
                isExpanded: true,
                icon: AkarSvgIcon(
                  AkarIconName.chevronDown,
                  style: AkarIconStyle.outline,
                  size: 18,
                  color: colors.textSecondary,
                ),
                style: AppTextStyles.titleMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
                items: years
                    .map(
                      (y) => DropdownMenuItem<String>(
                        value: y,
                        child: Text(
                          y,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedYear = val);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisbursementCard(
    AppColorScheme colors,
    PipDisbursementItem item,
  ) {
    final (fg, bg) = switch (item.status) {
      PipDisbursementStatus.berhasil => (colors.success, colors.successLight),
      PipDisbursementStatus.dalamProses => (
        colors.warningDark,
        colors.warningLight,
      ),
      PipDisbursementStatus.menunggu => (
        colors.textSecondary,
        colors.surfaceVariant,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.semesterLabel} · ${item.academicYear}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.dateLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                if (item.note != null && item.note!.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.note!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textMuted,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                PipAssistanceRecord.formatRupiah(item.amountRupiah),
                style: AppTextStyles.titleMedium.copyWith(
                  color: colors.primaryDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              JagaStatusBadge(
                label: item.status.label,
                foregroundColor: fg,
                backgroundColor: bg,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
