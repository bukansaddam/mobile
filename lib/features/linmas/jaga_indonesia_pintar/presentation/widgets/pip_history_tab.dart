import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/models/jaga_indonesia_pintar_models.dart';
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
  static const String _allYearsOption = 'Semua Tahun Ajaran';
  String _selectedYear = _allYearsOption;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final disbursements = widget.record.disbursements;
    final formattedAmount = PipAssistanceRecord.formatRupiah(
      widget.record.semesterAmountRupiah,
    );

    if (disbursements.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        child: _PipEmptyHistoryCard(
          record: widget.record,
          formattedAmount: formattedAmount,
          onContinueToForm: widget.onContinueToForm,
          onViewStatus: widget.onViewStatus,
        ),
      );
    }

    final years = <String>[
      _allYearsOption,
      ...{for (final item in disbursements) item.academicYear},
    ];
    final effectiveYear = years.contains(_selectedYear)
        ? _selectedYear
        : _allYearsOption;
    final filtered = effectiveYear == _allYearsOption
        ? disbursements
        : disbursements.where((e) => e.academicYear == effectiveYear).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: colors.primaryDark,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: effectiveYear,
                      isExpanded: true,
                      dropdownColor: colors.surface,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 14,
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      items: years
                          .map(
                            (year) => DropdownMenuItem<String>(
                              value: year,
                              child: Text(
                                year,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedYear = value);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _PipDisbursementCard(
              item: filtered[index],
            ),
          ),
        ),
      ],
    );
  }
}

class _PipEmptyHistoryCard extends StatelessWidget {
  final PipAssistanceRecord record;
  final String formattedAmount;
  final VoidCallback onContinueToForm;
  final VoidCallback onViewStatus;

  const _PipEmptyHistoryCard({
    required this.record,
    required this.formattedAmount,
    required this.onContinueToForm,
    required this.onViewStatus,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final needsData = record.stage == PipStage.pendingStudentData;

    return Container(
      width: double.infinity,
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
            decoration: BoxDecoration(
              color: colors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.history_rounded,
              size: 28,
              color: colors.primaryDark,
            ),
          ),
          const SizedBox(height: 14),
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
                ? 'Lengkapi data anak dan 4 dokumen wajib terlebih dahulu agar proses penerbitan Surat Keputusan dan penyaluran $formattedAmount per semester dapat dimulai.'
                : 'Riwayat penyaluran dana $formattedAmount per semester akan tercatat otomatis di sini setelah Surat Keputusan (SK) terbit dan pencairan diproses.',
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
                    onPressed: onContinueToForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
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
                    onPressed: onViewStatus,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: colors.primaryBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Lihat Progres Status',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colors.primaryDark,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _PipDisbursementCard extends StatelessWidget {
  final PipDisbursementItem item;

  const _PipDisbursementCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final formattedAmount = PipAssistanceRecord.formatRupiah(item.amountRupiah);

    final Color badgeFg;
    final Color badgeBg;
    switch (item.status) {
      case PipDisbursementStatus.berhasil:
        badgeFg = colors.success;
        badgeBg = colors.successLight;
      case PipDisbursementStatus.dalamProses:
        badgeFg = colors.warningDark;
        badgeBg = colors.warningLight;
      case PipDisbursementStatus.menunggu:
        badgeFg = colors.textSecondary;
        badgeBg = colors.surfaceVariant;
    }

    return Container(
      width: double.infinity,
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
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 14,
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.dateLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                if (item.note != null && item.note!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.note!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textMuted,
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
                formattedAmount,
                style: AppTextStyles.titleMedium.copyWith(
                  fontSize: 15,
                  color: colors.primaryDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              JagaStatusBadge(
                label: item.status.label,
                foregroundColor: badgeFg,
                backgroundColor: badgeBg,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
