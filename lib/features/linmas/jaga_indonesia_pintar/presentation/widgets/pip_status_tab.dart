import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/models/jaga_indonesia_pintar_models.dart';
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
    final formattedAmount = PipAssistanceRecord.formatRupiah(
      record.semesterAmountRupiah,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (record.stage == PipStage.pendingStudentData) ...[
            _PipNotificationActionCard(
              formattedAmount: formattedAmount,
              academicYear: record.academicYear,
              onContinue: onContinueToForm,
              onShowTerms: onShowTerms,
            ),
            const SizedBox(height: 16),
          ] else if (record.student != null) ...[
            _PipActiveStudentBanner(
              record: record,
              student: record.student!,
              formattedAmount: formattedAmount,
            ),
            const SizedBox(height: 16),
          ],
          Container(
            width: double.infinity,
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
                const SizedBox(height: 4),
                Text(
                  'Periode ${record.academicYear} · $formattedAmount / semester',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                _PipTimelineItem(
                  title: 'Data Siswa',
                  subtitle: record.stage == PipStage.pendingStudentData
                      ? 'Lengkapi data anak dan 4 dokumen wajib untuk validasi.'
                      : 'Valid',
                  statusBadge: record.stage == PipStage.pendingStudentData
                      ? 'Perlu Dilengkapi'
                      : null,
                  state: record.stage == PipStage.pendingStudentData
                      ? _StepNodeState.active
                      : _StepNodeState.completed,
                  isLast: false,
                ),
                _PipTimelineItem(
                  title: 'Penetapan Penerima (SK)',
                  subtitle: _decreeSubtitle(record),
                  statusBadge: record.stage == PipStage.waitingDecree
                      ? 'Menunggu SK'
                      : null,
                  state: _decreeNodeState(record.stage),
                  isLast: false,
                ),
                _PipTimelineItem(
                  title: 'Penyaluran Dana',
                  subtitle: _disbursementSubtitle(record, formattedAmount),
                  statusBadge: record.stage == PipStage.waitingDisbursement
                      ? 'Dalam Proses'
                      : null,
                  state: _disbursementNodeState(record.stage),
                  isLast: false,
                ),
                _PipTimelineItem(
                  title: 'Selesai',
                  subtitle: record.stage == PipStage.disbursed
                      ? 'Dana bantuan $formattedAmount telah disalurkan.'
                      : 'Menunggu penyaluran dana semester selesai.',
                  state: record.stage == PipStage.disbursed
                      ? _StepNodeState.completed
                      : _StepNodeState.pending,
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.infoLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.info.withValues(alpha: 0.25)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: colors.info),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Informasi status dapat berubah mengikuti proses validasi data, penerbitan Surat Keputusan, dan penyaluran dana per semester.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textPrimary,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _decreeSubtitle(PipAssistanceRecord record) {
    switch (record.stage) {
      case PipStage.pendingStudentData:
        return 'Diterbitkan setelah data siswa dan dokumen dinyatakan valid.';
      case PipStage.waitingDecree:
        return 'Data siswa sudah valid. Menunggu Surat Keputusan (SK) penerima keluar.';
      case PipStage.waitingDisbursement:
      case PipStage.disbursed:
        final dateText = record.decreeDateLabel ?? 'Sudah terbit';
        final number = record.decreeNumber;
        if (number != null && number.trim().isNotEmpty) {
          return 'Surat Keputusan: $dateText ($number)';
        }
        return 'Surat Keputusan: $dateText';
    }
  }

  String _disbursementSubtitle(
    PipAssistanceRecord record,
    String formattedAmount,
  ) {
    switch (record.stage) {
      case PipStage.pendingStudentData:
      case PipStage.waitingDecree:
        return 'Pencairan $formattedAmount per semester setelah SK terbit.';
      case PipStage.waitingDisbursement:
        return 'Menunggu pencairan $formattedAmount per semester. ${record.estimatedDisbursementLabel}';
      case PipStage.disbursed:
        return 'Penyaluran $formattedAmount per semester berhasil diproses.';
    }
  }

  _StepNodeState _decreeNodeState(PipStage stage) {
    switch (stage) {
      case PipStage.pendingStudentData:
        return _StepNodeState.pending;
      case PipStage.waitingDecree:
        return _StepNodeState.active;
      case PipStage.waitingDisbursement:
      case PipStage.disbursed:
        return _StepNodeState.completed;
    }
  }

  _StepNodeState _disbursementNodeState(PipStage stage) {
    switch (stage) {
      case PipStage.pendingStudentData:
      case PipStage.waitingDecree:
        return _StepNodeState.pending;
      case PipStage.waitingDisbursement:
        return _StepNodeState.active;
      case PipStage.disbursed:
        return _StepNodeState.completed;
    }
  }
}

class _PipNotificationActionCard extends StatelessWidget {
  final String formattedAmount;
  final String academicYear;
  final VoidCallback onContinue;
  final VoidCallback onShowTerms;

  const _PipNotificationActionCard({
    required this.formattedAmount,
    required this.academicYear,
    required this.onContinue,
    required this.onShowTerms,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    const notice = PipEligibilityNotice.sample;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.primaryBorder, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.notifications_active_outlined,
                  color: colors.primaryDark,
                  size: 24,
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
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.payments_outlined,
                  size: 18,
                  color: colors.primaryDark,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$formattedAmount / semester · Tahun Ajaran $academicYear',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: onContinue,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text(
                'Lanjutkan',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: onShowTerms,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: colors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Syarat & Ketentuan PIP',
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

class _PipActiveStudentBanner extends StatelessWidget {
  final PipAssistanceRecord record;
  final PipStudentProfile student;
  final String formattedAmount;

  const _PipActiveStudentBanner({
    required this.record,
    required this.student,
    required this.formattedAmount,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDone = record.stage == PipStage.disbursed;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.primaryBorder, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: colors.primaryLight,
            child: Text(
              student.initials,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: colors.primaryDark,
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
                const SizedBox(height: 6),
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
                const SizedBox(height: 2),
                Text(
                  '${student.schoolName} · ${student.educationLevel} Kelas ${student.gradeClass}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Bantuan $formattedAmount / semester',
                  style: AppTextStyles.bodySmall.copyWith(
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
}

enum _StepNodeState { completed, active, pending }

class _PipTimelineItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? statusBadge;
  final _StepNodeState state;
  final bool isLast;

  const _PipTimelineItem({
    required this.title,
    required this.subtitle,
    required this.state,
    required this.isLast,
    this.statusBadge,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final Color nodeFill;
    final Color nodeBorder;
    final Widget nodeChild;

    switch (state) {
      case _StepNodeState.completed:
        nodeFill = colors.success;
        nodeBorder = colors.success;
        nodeChild = Icon(Icons.check_rounded, size: 15, color: colors.onPrimary);
      case _StepNodeState.active:
        nodeFill = colors.primaryLight;
        nodeBorder = colors.primary;
        nodeChild = Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
          ),
        );
      case _StepNodeState.pending:
        nodeFill = colors.surfaceVariant;
        nodeBorder = colors.borderStrong;
        nodeChild = Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: colors.textMuted,
            shape: BoxShape.circle,
          ),
        );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: nodeFill,
                    shape: BoxShape.circle,
                    border: Border.all(color: nodeBorder, width: 2),
                  ),
                  child: nodeChild,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: state == _StepNodeState.completed
                          ? colors.success
                          : colors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontSize: 14,
                      color: state == _StepNodeState.pending
                          ? colors.textSecondary
                          : colors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (statusBadge != null) ...[
                    const SizedBox(height: 4),
                    JagaStatusBadge(
                      label: statusBadge!,
                      foregroundColor: colors.warningDark,
                      backgroundColor: colors.warningLight,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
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
