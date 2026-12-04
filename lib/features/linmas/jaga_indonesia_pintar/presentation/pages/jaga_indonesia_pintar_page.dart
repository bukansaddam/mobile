import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/models/jaga_indonesia_pintar_models.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/pip_student_form_page.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_history_tab.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_status_tab.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_student_tab.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class JagaIndonesiaPintarPage extends StatefulWidget {
  final PipDocumentPickerCallback? pickDocumentOverride;

  const JagaIndonesiaPintarPage({super.key, this.pickDocumentOverride});

  @override
  State<JagaIndonesiaPintarPage> createState() =>
      _JagaIndonesiaPintarPageState();
}

class _JagaIndonesiaPintarPageState extends State<JagaIndonesiaPintarPage> {
  Future<void> _openStudentForm({PipStudentProfile? initialProfile}) async {
    String? parentName;
    String? parentPhone;
    try {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        parentName = authState.user.name?.trim();
        parentPhone = authState.user.phoneNumber?.trim();
      }
    } catch (_) {}

    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => PipStudentFormPage(
          initialProfile: initialProfile,
          defaultParentName: parentName,
          defaultParentPhone: parentPhone,
          pickDocumentOverride: widget.pickDocumentOverride,
        ),
      ),
    );
  }

  void _openStatusPage() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (pageContext) => _PipDetailSubPage(
          title: 'Cek Status Penyaluran',
          builder: (record) => PipStatusTab(
            record: record,
            onContinueToForm: () => _openStudentForm(),
            onShowTerms: () => _showPipTermsSheet(pageContext),
          ),
        ),
      ),
    );
  }

  void _openHistoryPage() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (pageContext) => _PipDetailSubPage(
          title: 'Riwayat Penyaluran',
          builder: (record) => PipHistoryTab(
            record: record,
            onContinueToForm: () => _openStudentForm(),
            onViewStatus: () {
              Navigator.of(pageContext).pop();
              _openStatusPage();
            },
          ),
        ),
      ),
    );
  }

  void _openStudentPage() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _PipDetailSubPage(
          title: 'Data Siswa',
          builder: (record) => PipStudentTab(
            record: record,
            onContinueToForm: () => _openStudentForm(),
            onEditStudent: () =>
                _openStudentForm(initialProfile: record.student),
          ),
        ),
      ),
    );
  }

  void _showPipTermsSheet(BuildContext context) {
    final colors = context.appColors;
    const notice = PipEligibilityNotice.sample;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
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
              JagaStatusBadge(
                label: 'Informasi PIP',
                foregroundColor: colors.primaryDark,
                backgroundColor: colors.primaryLight,
              ),
              const SizedBox(height: 10),
              Text(
                'Syarat & Ketentuan PIP',
                style: AppTextStyles.headlineSmall.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                notice.childSummary,
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ...List.generate(notice.termsAndConditions.length, (index) {
                final text = notice.termsAndConditions[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: colors.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          text,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colors.textPrimary,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Mengerti',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppPageBar(title: 'Jaga Indonesia Pintar'),
      body: SafeArea(
        top: false,
        child: ValueListenableBuilder<PipAssistanceRecord>(
          valueListenable: PipAssistanceStore.instance,
          builder: (context, record, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PipEligibilityBanner(
                    record: record,
                    onPrimaryTap: record.stage == PipStage.pendingStudentData
                        ? () => _openStudentForm()
                        : () => _showPipTermsSheet(context),
                  ),
                  const SizedBox(height: 14),
                  _PipStatusSummaryCard(
                    record: record,
                    onTap: _openStatusPage,
                  ),
                  const SizedBox(height: 14),
                  _PipFeatureGrid(
                    onStatusTap: _openStatusPage,
                    onHistoryTap: _openHistoryPage,
                    onStudentTap: _openStudentPage,
                  ),
                  const SizedBox(height: 14),
                  _PipTermsTile(onTap: () => _showPipTermsSheet(context)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PipDetailSubPage extends StatelessWidget {
  final String title;
  final Widget Function(PipAssistanceRecord record) builder;

  const _PipDetailSubPage({required this.title, required this.builder});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppPageBar(title: title),
      body: SafeArea(
        top: false,
        child: ValueListenableBuilder<PipAssistanceRecord>(
          valueListenable: PipAssistanceStore.instance,
          builder: (context, record, _) => builder(record),
        ),
      ),
    );
  }
}

class _PipEligibilityBanner extends StatelessWidget {
  final PipAssistanceRecord record;
  final VoidCallback onPrimaryTap;

  const _PipEligibilityBanner({
    required this.record,
    required this.onPrimaryTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final needsData = record.stage == PipStage.pendingStudentData;
    final amountText = PipAssistanceRecord.formatRupiah(
      record.semesterAmountRupiah,
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: colors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -18,
            top: -18,
            child: Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 4,
            bottom: 0,
            child: IgnorePointer(
              child: Image.asset(
                'assets/menu_icons/pip_banner_books.webp',
                width: 120,
                height: 102,
                cacheWidth: 320,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Icon(
                  Icons.school_rounded,
                  size: 72,
                  color: Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 124, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  needsData
                      ? 'Selamat! Anda Lolos\nBantuan PIP Anak'
                      : 'PIP Mendukung\nPendidikan Anak Petugas',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  needsData
                      ? '$amountText / semester · Lengkapi data anak'
                      : 'Bantuan $amountText / semester',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.3,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 14),
                Material(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(999),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onPrimaryTap,
                    borderRadius: BorderRadius.circular(999),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              needsData ? 'Lanjutkan' : 'Selengkapnya',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: colors.textPrimary,
                          ),
                        ],
                      ),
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
}

class _PipStatusSummaryCard extends StatelessWidget {
  final PipAssistanceRecord record;
  final VoidCallback onTap;

  const _PipStatusSummaryCard({required this.record, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final amountText = PipAssistanceRecord.formatRupiah(
      record.semesterAmountRupiah,
    );

    final IconData statusIcon;
    final Color iconFg;
    final Color iconBg;
    final String statusTitle;
    final String statusSubtitle;

    switch (record.stage) {
      case PipStage.pendingStudentData:
        statusIcon = Icons.assignment_late_outlined;
        iconFg = colors.warningDark;
        iconBg = colors.warningLight;
        statusTitle = 'Perlu Lengkapi Data';
        statusSubtitle = 'Periode ${record.academicYear} · $amountText / semester';
      case PipStage.waitingDecree:
        statusIcon = Icons.hourglass_top_rounded;
        iconFg = colors.info;
        iconBg = colors.infoLight;
        statusTitle = 'Menunggu Surat Keputusan';
        statusSubtitle = 'Data siswa valid · $amountText / semester';
      case PipStage.waitingDisbursement:
        statusIcon = Icons.account_balance_wallet_outlined;
        iconFg = colors.primaryDark;
        iconBg = colors.primaryLight;
        statusTitle = 'Penyaluran Dalam Proses';
        statusSubtitle =
            'SK ${record.decreeDateLabel ?? 'terbit'} · $amountText / semester';
      case PipStage.disbursed:
        statusIcon = Icons.check_circle_rounded;
        iconFg = colors.success;
        iconBg = colors.successLight;
        statusTitle = 'Aktif · Dana Tersalurkan';
        statusSubtitle = 'Periode ${record.academicYear} · $amountText / semester';
    }

    return Semantics(
      button: true,
      label: 'Status Penyaluran PIP $statusTitle',
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Status Penyaluran PIP',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: iconBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(statusIcon, color: iconFg, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            statusTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontSize: 16,
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            statusSubtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colors.textMuted,
                      size: 22,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PipFeatureGrid extends StatelessWidget {
  final VoidCallback onStatusTap;
  final VoidCallback onHistoryTap;
  final VoidCallback onStudentTap;

  const _PipFeatureGrid({
    required this.onStatusTap,
    required this.onHistoryTap,
    required this.onStudentTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final tileExtent = 92.0 + ((textScale - 1.0).clamp(0.0, 1.0) * 28.0);

    final items = [
      (
        label: 'Cek Status\nPenyaluran',
        icon: Icons.fact_check_outlined,
        color: colors.primary,
        onTap: onStatusTap,
      ),
      (
        label: 'Riwayat\nPenyaluran',
        icon: Icons.history_rounded,
        color: colors.info,
        onTap: onHistoryTap,
      ),
      (
        label: 'Data\nSiswa',
        icon: Icons.person_outline_rounded,
        color: colors.emerald,
        onTap: onStudentTap,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        mainAxisExtent: tileExtent,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Semantics(
          button: true,
          label: item.label.replaceAll('\n', ' '),
          child: Material(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: item.onTap,
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                children: [
                  Positioned(
                    right: -12,
                    bottom: -14,
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: item.color.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 9,
                    bottom: 9,
                    child: Icon(item.icon, color: item.color, size: 24),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        item.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PipTermsTile extends StatelessWidget {
  final VoidCallback onTap;

  const _PipTermsTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: colors.primaryDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Syarat & Ketentuan PIP',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 14,
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ketentuan penerima dan 4 dokumen wajib',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
