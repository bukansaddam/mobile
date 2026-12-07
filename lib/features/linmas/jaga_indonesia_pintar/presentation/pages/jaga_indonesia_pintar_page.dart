import 'dart:async';

import 'package:akar/core/di/injection_container.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_assistance_bloc/pip_assistance_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_complaint_bloc/pip_complaint_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/pip_complaint_form_page.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/pip_complaint_list_page.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/pip_student_form_page.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_clean_menu_card.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_history_tab.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_hub_banner_card.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_status_tab.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_student_tab.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_terms_bottom_sheet.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Hub Utama fitur **Jaga Indonesia Pintar (Bantuan PIP Anak Petugas)** berbasis Tier 2 Pure BLoC.
/// Mendukung 4 state kelayakan (`notStarted`, `started`, `eligible`, `notEligible`), 3 kartu menu
/// `01C Clean White` untuk peserta/penerima, tile `Pengaduan & Bantuan PIP`, dan Modal S&K.
class JagaIndonesiaPintarPage extends StatefulWidget {
  final PipAssistanceBloc? assistanceBloc;
  final PipComplaintBloc? complaintBloc;
  final PipDocumentPickerCallback? pickDocumentOverride;
  final PipComplaintPhotoPickerCallback? pickComplaintPhotoOverride;

  const JagaIndonesiaPintarPage({
    super.key,
    this.assistanceBloc,
    this.complaintBloc,
    this.pickDocumentOverride,
    this.pickComplaintPhotoOverride,
  });

  @override
  State<JagaIndonesiaPintarPage> createState() =>
      _JagaIndonesiaPintarPageState();
}

class _JagaIndonesiaPintarPageState extends State<JagaIndonesiaPintarPage> {
  late final PipAssistanceBloc _assistanceBloc;
  late final PipComplaintBloc _complaintBloc;
  late final bool _ownsAssistanceBloc;
  late final bool _ownsComplaintBloc;

  @override
  void initState() {
    super.initState();
    _ownsAssistanceBloc = widget.assistanceBloc == null;
    _ownsComplaintBloc = widget.complaintBloc == null;
    _assistanceBloc = widget.assistanceBloc ?? sl<PipAssistanceBloc>();
    _complaintBloc = widget.complaintBloc ?? sl<PipComplaintBloc>();

    if (_assistanceBloc.state is PipAssistanceInitial) {
      _assistanceBloc.add(const LoadPipAssistanceEvent());
    }
    if (_complaintBloc.state is PipComplaintInitial) {
      _complaintBloc.add(const LoadPipComplaintsEvent());
    }
  }

  @override
  void dispose() {
    if (_ownsAssistanceBloc) {
      _assistanceBloc.close();
    }
    if (_ownsComplaintBloc) {
      _complaintBloc.close();
    }
    super.dispose();
  }

  Future<void> _openStudentForm(
    PipAssistanceRecord record, {
    PipStudentProfile? initialProfile,
  }) async {
    String? parentName;
    String? parentPhone;
    try {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        parentName = authState.user.name?.trim();
        parentPhone = authState.user.phoneNumber?.trim();
      }
    } catch (_) {}

    await Navigator.of(context).push<PipStudentProfile>(
      MaterialPageRoute<PipStudentProfile>(
        builder: (_) => BlocProvider<PipAssistanceBloc>.value(
          value: _assistanceBloc,
          child: PipStudentFormPage(
            initialProfile: initialProfile,
            defaultParentName: parentName,
            defaultParentPhone: parentPhone,
            requiredDocuments: record.requiredDocuments,
            pickDocumentOverride: widget.pickDocumentOverride,
          ),
        ),
      ),
    );
  }

  void _openStatusPage() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (pageContext) => BlocProvider<PipAssistanceBloc>.value(
          value: _assistanceBloc,
          child: _PipDetailSubPage(
            title: 'Cek Status Penyaluran',
            builder: (record) => PipStatusTab(
              record: record,
              onContinueToForm: () => _openStudentForm(record),
              onShowTerms: () => PipTermsBottomSheet.show(
                pageContext,
                notice: record.effectiveNotice,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openHistoryPage() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (pageContext) => BlocProvider<PipAssistanceBloc>.value(
          value: _assistanceBloc,
          child: _PipDetailSubPage(
            title: 'Riwayat Penyaluran',
            builder: (record) => PipHistoryTab(
              record: record,
              onContinueToForm: () => _openStudentForm(record),
              onViewStatus: () {
                Navigator.of(pageContext).pop();
                _openStatusPage();
              },
            ),
          ),
        ),
      ),
    );
  }

  void _openStudentPage() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<PipAssistanceBloc>.value(
          value: _assistanceBloc,
          child: _PipDetailSubPage(
            title: 'Data Siswa',
            builder: (record) => PipStudentTab(
              record: record,
              onContinueToForm: () => _openStudentForm(record),
              onEditStudent: () =>
                  _openStudentForm(record, initialProfile: record.student),
            ),
          ),
        ),
      ),
    );
  }

  void _openComplaintsPage(PipAssistanceRecord record) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<PipComplaintBloc>.value(
          value: _complaintBloc,
          child: PipComplaintListPage(
            activeStudent: record.student,
            academicYear: record.academicYear,
            eligibilityStatus: record.eligibilityStatus,
            pickPhotoOverride: widget.pickComplaintPhotoOverride,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return MultiBlocProvider(
      providers: [
        BlocProvider<PipAssistanceBloc>.value(value: _assistanceBloc),
        BlocProvider<PipComplaintBloc>.value(value: _complaintBloc),
      ],
      child: BlocListener<PipAssistanceBloc, PipAssistanceState>(
        listenWhen: (prev, curr) {
          if (curr is! PipAssistanceLoaded) return false;
          final prevAction = prev is PipAssistanceLoaded
              ? prev.actionMessage
              : null;
          final prevError = prev is PipAssistanceLoaded
              ? prev.errorMessage
              : null;
          return (curr.actionMessage != null &&
                  curr.actionMessage != prevAction) ||
              (curr.errorMessage != null && curr.errorMessage != prevError);
        },
        listener: (context, state) {
          if (state is PipAssistanceLoaded) {
            if (state.errorMessage != null) {
              AppToast.showError(context, message: state.errorMessage!);
            } else if (state.actionMessage != null) {
              AppToast.showSuccess(context, message: state.actionMessage!);
            }
          }
        },
        child: Scaffold(
          backgroundColor: colors.background,
          appBar: const AppPageBar(title: 'Jaga Indonesia Pintar'),
          body: BlocBuilder<PipAssistanceBloc, PipAssistanceState>(
            builder: (context, state) {
              if (state is PipAssistanceInitial ||
                  state is PipAssistanceLoading) {
                return Center(
                  child: CircularProgressIndicator(color: colors.primary),
                );
              }

              if (state is PipAssistanceError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.message,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => _assistanceBloc.add(
                            const LoadPipAssistanceEvent(),
                          ),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final record = (state as PipAssistanceLoaded).record;
              return RefreshIndicator(
                onRefresh: () async {
                  final assistanceDone = Completer<void>();
                  final complaintDone = Completer<void>();
                  _assistanceBloc.add(
                    RefreshPipAssistanceEvent(completer: assistanceDone),
                  );
                  _complaintBloc.add(
                    LoadPipComplaintsEvent(completer: complaintDone),
                  );
                  await Future.wait([
                    assistanceDone.future,
                    complaintDone.future,
                  ]);
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PipHubBannerCard(
                        record: record,
                        onActionTap: () {
                          if (record.canAccessProgramMenus &&
                              (record.stage == PipStage.pendingStudentData ||
                                  record.student == null)) {
                            _openStudentForm(record);
                          } else {
                            PipTermsBottomSheet.show(
                              context,
                              notice: record.effectiveNotice,
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      _HubStatusSummaryCard(
                        record: record,
                        onTap: record.canAccessProgramMenus
                            ? _openStatusPage
                            : null,
                      ),
                      if (record.canAccessProgramMenus) ...[
                        const SizedBox(height: 14),
                        _buildThreeMenuGrid(colors, record),
                      ],
                      const SizedBox(height: 14),
                      BlocBuilder<PipComplaintBloc, PipComplaintState>(
                        builder: (context, cState) {
                          final openCount = cState is PipComplaintLoaded
                              ? cState.activeOpenCount
                              : 0;
                          return _HubActionTile(
                            icon: AkarIconName.chat,
                            iconBg: colors.warningLight,
                            iconColor: colors.warningDark,
                            title: 'Pengaduan & Bantuan PIP',
                            subtitle: _pengaduanSubtitle(record),
                            badgeLabel: openCount > 0
                                ? '$openCount Diproses'
                                : null,
                            onTap: () => _openComplaintsPage(record),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      _HubActionTile(
                        icon: AkarIconName.info,
                        iconBg: colors.primaryLight,
                        iconColor: colors.primaryDark,
                        title: 'Syarat & Ketentuan PIP',
                        subtitle: 'Ketentuan penerima dan dokumen wajib',
                        onTap: () => PipTermsBottomSheet.show(
                          context,
                          notice: record.effectiveNotice,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildThreeMenuGrid(
    AppColorScheme colors,
    PipAssistanceRecord record,
  ) {
    final uploadedDocs =
        record.student?.uploadedCountFor(record.requiredDocuments) ?? 0;
    final totalDocs = record.requiredDocuments.length;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: PipCleanMenuCard(
            title: 'Cek Status\nPenyaluran',
            subtitle: '${record.completedStageNumber}/4 tahap',
            icon: AkarIconName.cekStatus,
            accentColor: colors.primary,
            onTap: _openStatusPage,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: PipCleanMenuCard(
            title: 'Riwayat\nPenyaluran',
            subtitle: '${record.disbursements.length} data',
            icon: AkarIconName.riwayat,
            accentColor: colors.info,
            onTap: _openHistoryPage,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: PipCleanMenuCard(
            title: 'Data\nSiswa',
            subtitle: '$uploadedDocs/$totalDocs dok',
            icon: AkarIconName.dataSiswa,
            accentColor: colors.indigo,
            onTap: _openStudentPage,
          ),
        ),
      ],
    );
  }

  String _pengaduanSubtitle(PipAssistanceRecord record) {
    switch (record.eligibilityStatus) {
      case PipEligibilityStatus.notStarted:
        return 'Tanya jadwal seleksi atau kendala akun PIP';
      case PipEligibilityStatus.started:
        return 'Tanya proses pendaftaran atau kendala dokumen PIP';
      case PipEligibilityStatus.notEligible:
        return 'Ajukan sanggah status atau tanya kendala PIP';
      case PipEligibilityStatus.eligible:
        return record.stage == PipStage.pendingStudentData
            ? 'Laporkan kendala data, dokumen, atau dana'
            : 'Laporkan kendala data, SK, atau pencairan';
    }
  }
}

class _HubStatusSummaryCard extends StatelessWidget {
  final PipAssistanceRecord record;
  final VoidCallback? onTap;

  const _HubStatusSummaryCard({required this.record, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final amount = PipAssistanceRecord.formatRupiah(
      record.semesterAmountRupiah,
    );

    final (AkarIconName icon, Color iconBg, Color iconColor, String title, String sub) =
        switch (record.eligibilityStatus) {
          PipEligibilityStatus.notStarted => (
            AkarIconName.calendar,
            colors.infoLight,
            colors.info,
            'Seleksi Belum Dimulai',
            'Periode ${record.academicYear} · Jadwal segera diumumkan',
          ),
          PipEligibilityStatus.started =>
            record.student == null ||
                    record.stage == PipStage.pendingStudentData
                ? (
                    AkarIconName.laporanInsidentil,
                    colors.primaryLight,
                    colors.primaryDark,
                    'Pendaftaran PIP Dibuka',
                    'Periode ${record.academicYear} · Lengkapi data anak untuk ikut seleksi',
                  )
                : (
                    AkarIconName.hourglass,
                    colors.infoLight,
                    colors.info,
                    'Menunggu Hasil Seleksi',
                    'Data pendaftaran terkirim · Masih dapat diperbarui sebelum penetapan',
                  ),
          PipEligibilityStatus.notEligible => (
            AkarIconName.info,
            colors.surfaceElevated,
            colors.textSecondary,
            'Belum Masuk Kuota ${record.academicYear}',
            'Akun belum terdaftar penerima periode berjalan',
          ),
          PipEligibilityStatus.eligible => switch (record.stage) {
            PipStage.pendingStudentData => (
              AkarIconName.laporanInsidentil,
              colors.warningLight,
              colors.warningDark,
              'Perlu Lengkapi Data',
              'Periode ${record.academicYear} · $amount / semester',
            ),
            PipStage.waitingDecree => (
              AkarIconName.hourglass,
              colors.infoLight,
              colors.info,
              'Menunggu Surat Keputusan',
              'Data siswa valid · $amount / semester',
            ),
            PipStage.waitingDisbursement => (
              AkarIconName.pembayaran,
              colors.primaryLight,
              colors.primaryDark,
              'Penyaluran Dalam Proses',
              'SK ${record.decreeDateLabel ?? 'terbit'} · $amount / semester',
            ),
            PipStage.disbursed => (
              AkarIconName.cekStatus,
              colors.successLight,
              colors.success,
              'Aktif · Dana Tersalurkan',
              'Periode ${record.academicYear} · $amount / semester',
            ),
          },
        };

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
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
                'Status Penyaluran PIP',
                style: AppTextStyles.labelMedium.copyWith(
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
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: AkarSvgIcon(
                      icon,
                      style: AkarIconStyle.bulk,
                      size: 24,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMedium.copyWith(
                            color: colors.textPrimary,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sub,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: 8),
                    AkarSvgIcon(
                      AkarIconName.chevronRight,
                      style: AkarIconStyle.outline,
                      size: 18,
                      color: colors.textMuted,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HubActionTile extends StatelessWidget {
  final AkarIconName icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String? badgeLabel;
  final VoidCallback onTap;

  const _HubActionTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.badgeLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AkarSvgIcon(
                  icon,
                  style: AkarIconStyle.bulk,
                  size: 22,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleMedium.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (badgeLabel != null) ...[
                          const SizedBox(width: 6),
                          JagaStatusBadge(
                            label: badgeLabel!,
                            foregroundColor: colors.warningDark,
                            backgroundColor: colors.warningLight,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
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
              AkarSvgIcon(
                AkarIconName.chevronRight,
                style: AkarIconStyle.outline,
                size: 18,
                color: colors.textMuted,
              ),
            ],
          ),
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
      body: BlocBuilder<PipAssistanceBloc, PipAssistanceState>(
        builder: (context, state) {
          if (state is! PipAssistanceLoaded) {
            return Center(
              child: CircularProgressIndicator(color: colors.primary),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              final done = Completer<void>();
              context.read<PipAssistanceBloc>().add(
                RefreshPipAssistanceEvent(completer: done),
              );
              await done.future;
            },
            child: builder(state.record),
          );
        },
      ),
    );
  }
}
