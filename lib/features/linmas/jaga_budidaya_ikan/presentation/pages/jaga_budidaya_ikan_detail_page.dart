import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/utils/report_point_policy.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_dialogs.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/fullscreen_image_viewer.dart';
import 'package:akar/core/widgets/fullscreen_video_viewer.dart';
import 'package:akar/core/widgets/report_point_banner_strip.dart';
import 'package:akar/core/widgets/state_views.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/bloc/jaga_budidaya_ikan_detail_bloc/jaga_budidaya_ikan_detail_bloc.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/widgets/budidaya_ikan_status_stepper.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/widgets/budidaya_ikan_ui_helpers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class JagaBudidayaIkanDetailPage extends StatefulWidget {
  final int reportId;

  const JagaBudidayaIkanDetailPage({super.key, required this.reportId});

  @override
  State<JagaBudidayaIkanDetailPage> createState() =>
      _JagaBudidayaIkanDetailPageState();
}

class _JagaBudidayaIkanDetailPageState
    extends State<JagaBudidayaIkanDetailPage> {
  bool _didMutate = false;

  Future<void> _openInMaps(double lat, double lng) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _onEdit(BudidayaIkanReportEntity report) async {
    final changed = await context.pushNamed<bool>(
      AppRouter.jagaBudidayaIkanForm,
      extra: report,
    );
    if (!mounted || changed != true) return;
    _didMutate = true;
    context.read<JagaBudidayaIkanDetailBloc>().add(
      FetchBudidayaIkanReportDetailEvent(report.id),
    );
  }

  Future<void> _onDelete(BudidayaIkanReportEntity report) async {
    final confirmed = await AppDialogs.showConfirmation(
      context,
      title: 'Hapus Laporan?',
      message:
          'Laporan kondisi untuk ${report.siteName} akan dihapus permanen dan tidak dapat dikembalikan.',
      confirmText: 'Ya, Hapus',
      cancelText: 'Batal',
      isDestructive: true,
    );
    if (!mounted || confirmed != true) return;
    context.read<JagaBudidayaIkanDetailBloc>().add(
      DeleteBudidayaIkanReportEvent(report.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_didMutate);
      },
      child:
          BlocConsumer<JagaBudidayaIkanDetailBloc, JagaBudidayaIkanDetailState>(
            listenWhen: (prev, curr) =>
                prev.deleteSuccess != curr.deleteSuccess ||
                prev.actionErrorMessage != curr.actionErrorMessage,
            listener: (context, state) {
              if (state.deleteSuccess) {
                AppToast.showSuccess(
                  context,
                  message: 'Laporan Jaga Budidaya Ikan berhasil dihapus.',
                );
                context.read<JagaBudidayaIkanDetailBloc>().add(
                  const ClearBudidayaIkanDetailFeedbackEvent(),
                );
                Navigator.of(context).pop(true);
              } else if (state.actionErrorMessage != null &&
                  state.actionErrorMessage!.isNotEmpty) {
                AppToast.showError(
                  context,
                  message: state.actionErrorMessage!,
                );
                context.read<JagaBudidayaIkanDetailBloc>().add(
                  const ClearBudidayaIkanDetailFeedbackEvent(),
                );
              }
            },
            builder: (context, state) {
              final report = state.report;

              return Scaffold(
                backgroundColor: colors.background,
                appBar: AppPageBar(
                  title: 'Detail Laporan',
                  onBackPressed: () => Navigator.of(context).pop(_didMutate),
                ),
                bottomNavigationBar: (report != null && report.canEditOrDelete)
                    ? Container(
                        decoration: BoxDecoration(
                          color: colors.surface,
                          border: Border(top: BorderSide(color: colors.border)),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: state.isDeleting
                                        ? null
                                        : () => _onDelete(report),
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(48, 48),
                                      foregroundColor: colors.errorDark,
                                      side: BorderSide(
                                        color: colors.errorBorder,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: state.isDeleting
                                        ? SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: colors.errorDark,
                                            ),
                                          )
                                        : const Text('Hapus'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton(
                                    onPressed: state.isDeleting
                                        ? null
                                        : () => _onEdit(report),
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(48, 48),
                                      backgroundColor: colors.primary,
                                      foregroundColor: colors.onPrimary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text('Ubah Laporan'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : null,
                body: _buildBody(context, state, colors),
              );
            },
          ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    JagaBudidayaIkanDetailState state,
    AppColorScheme colors,
  ) {
    if (state.status == JagaBudidayaIkanDetailStatus.initial ||
        state.status == JagaBudidayaIkanDetailStatus.loading) {
      return Center(child: CircularProgressIndicator(color: colors.primary));
    }

    if (state.status == JagaBudidayaIkanDetailStatus.failure ||
        state.report == null) {
      return ErrorStateView(
        message: state.errorMessage ?? 'Gagal memuat detail laporan.',
        onRetry: () {
          context.read<JagaBudidayaIkanDetailBloc>().add(
            FetchBudidayaIkanReportDetailEvent(widget.reportId),
          );
        },
      );
    }

    final report = state.report!;
    final statusStyle = BudidayaIkanUiHelpers.statusStyle(report.status, colors);
    final conditionStyle = BudidayaIkanUiHelpers.conditionStyle(
      report.conditionStatus,
      colors,
    );
    final pointInfo = ReportPointPolicy.resolve(
      category: ReportPointCategory.jagaBudidayaIkan,
      statusCode: report.statusCode,
      apiPoints: report.pointsAwarded,
      timelineTypes: report.statusHistory.map((e) => e.status),
    );

    final adminResponse = (report.rejectionReason ?? '').trim().isNotEmpty
        ? report.rejectionReason!.trim()
        : (report.adminNotes ?? '').trim();

    return RefreshIndicator(
      color: colors.primary,
      onRefresh: () async {
        context.read<JagaBudidayaIkanDetailBloc>().add(
          FetchBudidayaIkanReportDetailEvent(report.id),
        );
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: statusStyle.background,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: statusStyle.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AkarSvgIcon(
                        AkarIconName.info,
                        style: AkarIconStyle.bold,
                        color: statusStyle.foreground,
                        cutoutColor: statusStyle.background,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          report.statusLabel,
                          style: AppTextStyles.titleMedium.copyWith(
                            color: statusStyle.foreground,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  ReportPointBannerStrip(
                    info: pointInfo,
                    dividerColor: statusStyle.border,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.border),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceElevated,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: colors.border),
                        ),
                        child: Text(
                          report.ticketNumber,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: colors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        BudidayaIkanUiHelpers.formatDateTime(report.createdAt),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _DetailPill(
                        label: report.conditionStatus.label,
                        background: conditionStyle.background,
                        border: conditionStyle.border,
                        foreground: conditionStyle.foreground,
                      ),
                      if (report.urgencyLevel != null)
                        Builder(
                          builder: (context) {
                            final u = BudidayaIkanUiHelpers.urgencyStyle(
                              report.urgencyLevel!,
                              colors,
                            );
                            return _DetailPill(
                              label: 'Urgensi: ${report.urgencyLevel!.label}',
                              background: u.background,
                              border: u.border,
                              foreground: u.foreground,
                            );
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    report.title,
                    style: AppTextStyles.titleLarge.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lokasi Budidaya Terkait',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: colors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          report.siteCode != null &&
                                  report.siteCode!.isNotEmpty
                              ? '${report.siteName} (${report.siteCode})'
                              : report.siteName,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Jenis Ikan / Komoditas',
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: colors.textMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    report.fishType.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Fase Budidaya',
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: colors.textMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    report.cultivationStage.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Wilayah & Alamat',
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: colors.textMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    report.locationSubtitle.isNotEmpty
                                        ? report.locationSubtitle
                                        : report.address,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (report.latitude != 0 && report.longitude != 0)
                              TextButton(
                                onPressed: () => _openInMaps(
                                  report.latitude,
                                  report.longitude,
                                ),
                                child: Text(
                                  'Buka Peta',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: colors.primaryDark,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (report.issueTags.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Kendala Ditemukan',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: report.issueTags
                          .map(
                            (tag) => _DetailPill(
                              label: tag.label,
                              background: colors.errorLight,
                              border: colors.errorBorder,
                              foreground: colors.errorDark,
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    'Catatan Lapangan',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    report.description,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  if (report.attachments.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Lampiran Bukti (${report.attachments.length} media)',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 88,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: report.attachments.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, idx) {
                          final item = report.attachments[idx];
                          return GestureDetector(
                            onTap: () {
                              if (item.isVideo) {
                                FullscreenVideoViewer.show(
                                  context,
                                  pathOrUrl: item.url,
                                );
                              } else {
                                FullscreenImageViewer.show(
                                  context,
                                  imagePathOrUrl: item.url,
                                );
                              }
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: 88,
                                height: 88,
                                child: item.isVideo
                                    ? Container(
                                        color: colors.warningLight,
                                        alignment: Alignment.center,
                                        child: AkarSvgIcon(
                                          AkarIconName.video,
                                          color: colors.warningDark,
                                          size: 28,
                                        ),
                                      )
                                    : AppNetworkImage(
                                        imageUrl: item.url,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (adminResponse.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: (report.rejectionReason ?? '').trim().isNotEmpty
                      ? colors.errorLight
                      : colors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: (report.rejectionReason ?? '').trim().isNotEmpty
                        ? colors.errorBorder
                        : colors.primaryBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (report.rejectionReason ?? '').trim().isNotEmpty
                          ? 'Alasan Penolakan'
                          : 'Tanggapan Admin Wilayah',
                      style: AppTextStyles.labelMedium.copyWith(
                        color: (report.rejectionReason ?? '').trim().isNotEmpty
                            ? colors.errorDark
                            : colors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      adminResponse,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: (report.rejectionReason ?? '').trim().isNotEmpty
                            ? colors.errorDark
                            : colors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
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
                    'Perkembangan Status Laporan',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  BudidayaIkanStatusStepper(status: report.status),
                  if (report.statusHistory.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    ...report.statusHistory.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(top: 6),
                              decoration: BoxDecoration(
                                color: colors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.statusLabel,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (entry.note != null &&
                                      entry.note!.trim().isNotEmpty)
                                    Text(
                                      entry.note!,
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  Text(
                                    BudidayaIkanUiHelpers.formatDateTime(
                                      entry.createdAt,
                                    ),
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: colors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailPill extends StatelessWidget {
  final String label;
  final Color background;
  final Color border;
  final Color foreground;

  const _DetailPill({
    required this.label,
    required this.background,
    required this.border,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
