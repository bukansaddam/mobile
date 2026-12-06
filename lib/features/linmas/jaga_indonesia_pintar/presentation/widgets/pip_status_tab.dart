import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:material_ui/material_ui.dart';

class PipStatusTab extends StatelessWidget {
  final PipAssistanceRecord record;
  final VoidCallback onContinueToForm;
  final VoidCallback onShowTerms;

  const PipStatusTab({
    super.key,
    required this.record,
    required this.onContinueToForm,
    required this.onShowTerms,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final amountLabel = PipAssistanceRecord.formatRupiah(
      record.semesterAmountRupiah,
    );
    const notice = PipEligibilityNotice.standard;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (record.stage == PipStage.pendingStudentData)
            _buildNotificationActionCard(colors, notice, amountLabel)
          else if (record.student != null)
            _buildActiveStudentBanner(colors, record.student!, amountLabel),
          const SizedBox(height: 14),
          _buildTimelineCard(colors, amountLabel),
          const SizedBox(height: 14),
          _buildDisclaimerBanner(colors),
        ],
      ),
    );
  }

  Widget _buildNotificationActionCard(
    AppColorScheme colors,
    PipEligibilityNotice notice,
    String amountLabel,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.primaryBorder, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AkarSvgIcon(
                  AkarIconName.notification,
                  style: AkarIconStyle.bulk,
                  size: 22,
                  color: colors.primaryDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JagaStatusBadge(
                      label: 'Bantuan PIP Tersedia',
                      foregroundColor: colors.primaryDark,
                      backgroundColor: colors.primaryLight,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notice.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            notice.summary,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                AkarSvgIcon(
                  AkarIconName.pembayaran,
                  style: AkarIconStyle.bulk,
                  size: 18,
                  color: colors.primaryDark,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$amountLabel / semester · Tahun Ajaran ${record.academicYear}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: onContinueToForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Lanjutkan',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 6),
                  AkarSvgIcon(
                    AkarIconName.chevronRight,
                    style: AkarIconStyle.outline,
                    size: 18,
                    color: colors.onPrimary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 46,
            child: OutlinedButton(
              onPressed: onShowTerms,
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.primaryDark,
                side: BorderSide(color: colors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Syarat & Ketentuan PIP',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveStudentBanner(
    AppColorScheme colors,
    PipStudentProfile student,
    String amountLabel,
  ) {
    final isDone = record.stage == PipStage.disbursed;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.primaryBorder, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Text(
              student.initials,
              style: AppTextStyles.titleMedium.copyWith(
                color: colors.primaryDark,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JagaStatusBadge(
                  label: record.stageBadgeLabel,
                  foregroundColor: isDone ? colors.success : colors.primaryDark,
                  backgroundColor: isDone
                      ? colors.successLight
                      : colors.primaryLight,
                ),
                const SizedBox(height: 4),
                Text(
                  student.studentName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'NISN: ${student.nisn}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                Text(
                  '${student.schoolName} · ${student.educationLevel} Kelas ${student.gradeClass}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Bantuan $amountLabel / semester',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: colors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineCard(AppColorScheme colors, String amountLabel) {
    final stageIdx = record.stage.index;
    final decreeMeta = record.decreeDateLabel != null
        ? 'Surat Keputusan: ${record.decreeDateLabel}${record.decreeNumber != null ? ' (${record.decreeNumber})' : ''}'
        : 'Surat Keputusan penerima telah diterbitkan.';

    final items = [
      _TimelineStepData(
        title: 'Data Siswa',
        subtitle: stageIdx == 0
            ? 'Lengkapi data anak dan dokumen wajib untuk validasi.'
            : 'Valid',
        state: stageIdx == 0 ? _StepVisual.active : _StepVisual.completed,
        badgeLabel: stageIdx == 0 ? 'Perlu Dilengkapi' : null,
      ),
      _TimelineStepData(
        title: 'Penetapan Penerima (SK)',
        subtitle: stageIdx == 0
            ? 'Diterbitkan setelah data siswa dan dokumen dinyatakan valid.'
            : stageIdx == 1
            ? 'Data siswa sudah valid. Menunggu Surat Keputusan (SK) penerima keluar.'
            : decreeMeta,
        state: stageIdx < 1
            ? _StepVisual.pending
            : stageIdx == 1
            ? _StepVisual.active
            : _StepVisual.completed,
        badgeLabel: stageIdx == 1 ? 'Menunggu SK' : null,
      ),
      _TimelineStepData(
        title: 'Penyaluran Dana',
        subtitle: stageIdx < 2
            ? 'Pencairan $amountLabel per semester setelah SK terbit.'
            : stageIdx == 2
            ? 'Menunggu pencairan $amountLabel per semester. ${record.estimatedDisbursementLabel}'
            : 'Penyaluran $amountLabel per semester berhasil diproses.',
        state: stageIdx < 2
            ? _StepVisual.pending
            : stageIdx == 2
            ? _StepVisual.active
            : _StepVisual.completed,
        badgeLabel: stageIdx == 2 ? 'Dalam Proses' : null,
      ),
      _TimelineStepData(
        title: 'Selesai',
        subtitle: stageIdx < 3
            ? 'Menunggu penyaluran dana semester selesai.'
            : 'Dana bantuan $amountLabel telah disalurkan.',
        state: stageIdx < 3 ? _StepVisual.pending : _StepVisual.completed,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progres Penyaluran PIP',
            style: AppTextStyles.titleMedium.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Periode ${record.academicYear} · $amountLabel / semester',
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < items.length; i++)
            _TimelineStepRow(
              data: items[i],
              isLast: i == items.length - 1,
            ),
        ],
      ),
    );
  }

  Widget _buildDisclaimerBanner(AppColorScheme colors) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.infoLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.info.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AkarSvgIcon(
            AkarIconName.info,
            style: AkarIconStyle.bulk,
            size: 18,
            color: colors.info,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Informasi status dapat berubah mengikuti proses validasi data, penerbitan Surat Keputusan, dan penyaluran dana per semester.',
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _StepVisual { completed, active, pending }

class _TimelineStepData {
  final String title;
  final String subtitle;
  final _StepVisual state;
  final String? badgeLabel;

  const _TimelineStepData({
    required this.title,
    required this.subtitle,
    required this.state,
    this.badgeLabel,
  });
}

class _TimelineStepRow extends StatelessWidget {
  final _TimelineStepData data;
  final bool isLast;

  const _TimelineStepRow({required this.data, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final Widget node;
    final Color lineColor;
    final Color titleColor;

    switch (data.state) {
      case _StepVisual.completed:
        node = AkarSvgIcon(
          AkarIconName.cekStatus,
          style: AkarIconStyle.bold,
          size: 24,
          color: colors.success,
          cutoutColor: colors.onPrimary,
        );
        lineColor = colors.success;
        titleColor = colors.textPrimary;
      case _StepVisual.active:
        node = Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.primaryLight,
            shape: BoxShape.circle,
            border: Border.all(color: colors.primary, width: 2),
          ),
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: colors.primary,
              shape: BoxShape.circle,
            ),
          ),
        );
        lineColor = colors.border;
        titleColor = colors.textPrimary;
      case _StepVisual.pending:
        node = Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            shape: BoxShape.circle,
            border: Border.all(color: colors.borderStrong, width: 2),
          ),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: colors.textMuted,
              shape: BoxShape.circle,
            ),
          ),
        );
        lineColor = colors.border;
        titleColor = colors.textSecondary;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                node,
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: lineColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: titleColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (data.badgeLabel != null) ...[
                    const SizedBox(height: 4),
                    JagaStatusBadge(
                      label: data.badgeLabel!,
                      foregroundColor: colors.warningDark,
                      backgroundColor: colors.warningLight,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    data.subtitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
