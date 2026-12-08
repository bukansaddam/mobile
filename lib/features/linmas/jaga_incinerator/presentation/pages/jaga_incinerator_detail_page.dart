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
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_detail_bloc/jaga_incinerator_detail_bloc.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/widgets/incinerator_status_stepper.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/widgets/incinerator_ui_helpers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class JagaIncineratorDetailPage extends StatefulWidget {
  final int reportId;

  const JagaIncineratorDetailPage({super.key, required this.reportId});

  @override
  State<JagaIncineratorDetailPage> createState() =>
      _JagaIncineratorDetailPageState();
}

class _JagaIncineratorDetailPageState extends State<JagaIncineratorDetailPage> {
  bool _didMutate = false;

  Future<void> _openInMaps(double lat, double lng) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _onEdit(IncineratorReportEntity report) async {
    final changed = await context.pushNamed<bool>(
      AppRouter.jagaIncineratorForm,
      extra: report,
    );
    if (!mounted || changed != true) return;
    _didMutate = true;
    context.read<JagaIncineratorDetailBloc>().add(
      FetchIncineratorReportDetailEvent(report.id),
    );
  }

  Future<void> _onDelete(IncineratorReportEntity report) async {
    final confirmed = await AppDialogs.showConfirmation(
      context,
      title: 'Hapus Laporan?',
      message:
          'Laporan kondisi untuk ${report.unitName} akan dihapus permanen dan tidak dapat dikembalikan.',
      confirmText: 'Ya, Hapus',
      cancelText: 'Batal',
      isDestructive: true,
    );
    if (!mounted || confirmed != true) return;
    context.read<JagaIncineratorDetailBloc>().add(
      DeleteIncineratorReportEvent(report.id),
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
      child: BlocConsumer<JagaIncineratorDetailBloc, JagaIncineratorDetailState>(
        listenWhen: (prev, curr) =>
            prev.deleteSuccess != curr.deleteSuccess ||
            prev.actionErrorMessage != curr.actionErrorMessage,
        listener: (context, state) {
          if (state.deleteSuccess) {
            AppToast.showSuccess(
              context,
              message: 'Laporan Jaga Incinerator berhasil dihapus.',
            );
            context.read<JagaIncineratorDetailBloc>().add(
              const ClearIncineratorDetailFeedbackEvent(),
            );
            Navigator.of(context).pop(true);
          } else if (state.actionErrorMessage != null &&
              state.actionErrorMessage!.isNotEmpty) {
            AppToast.showError(context, message: state.actionErrorMessage!);
            context.read<JagaIncineratorDetailBloc>().add(
              const ClearIncineratorDetailFeedbackEvent(),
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
            bottomNavigationBar:
                (report != null && report.canEditOrDelete)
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
                                  side: BorderSide(color: colors.errorBorder),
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
    JagaIncineratorDetailState state,
    AppColorScheme colors,
  ) {
    if (state.status == JagaIncineratorDetailStatus.initial ||
        state.status == JagaIncineratorDetailStatus.loading) {
      return Center(child: CircularProgressIndicator(color: colors.primary));
    }

    if (state.status == JagaIncineratorDetailStatus.failure ||
        state.report == null) {
      return ErrorStateView(
        message: state.errorMessage ?? 'Gagal memuat detail laporan.',
        onRetry: () {
          context.read<JagaIncineratorDetailBloc>().add(
            FetchIncineratorReportDetailEvent(widget.reportId),
          );
        },
      );
    }

    final report = state.report!;
    final statusStyle = IncineratorUiHelpers.reportStatusStyle(
      report.status,
      colors,
    );
    final conditionStyle = IncineratorUiHelpers.conditionStyle(
      report.conditionStatus,
      colors,
    );
    final pointInfo = ReportPointPolicy.resolve(
      category: ReportPointCategory.jagaIncinerator,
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
        context.read<JagaIncineratorDetailBloc>().add(
          FetchIncineratorReportDetailEvent(report.id),
        );
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Top Status Banner + Points Strip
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
                        IncineratorUiHelpers.reportStatusIcon(report.status),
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

            // 2. Unified White Main Detail Card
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
                        IncineratorUiHelpers.formatDateTime(report.createdAt),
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
                      _Pill(
                        label: report.conditionStatus.label,
                        background: conditionStyle.background,
                        border: conditionStyle.border,
                        foreground: conditionStyle.foreground,
                      ),
                      if (report.urgencyLevel != null)
                        Builder(
                          builder: (context) {
                            final u = IncineratorUiHelpers.urgencyStyle(
                              report.urgencyLevel!,
                              colors,
                            );
                            return _Pill(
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
                  const SizedBox(height: 8),
                  Text(
                    report.description,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: colors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  if (report.issueTags.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Komponen / Kendala',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: report.issueTags.map((tag) {
                        return _Pill(
                          label: tag.label,
                          background: colors.orangeLight,
                          border: colors.warningBorder,
                          foreground: colors.warningDark,
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: colors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                report.unitName,
                                style: AppTextStyles.titleMedium.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (report.unitCode != null &&
                                report.unitCode!.isNotEmpty)
                              Text(
                                report.unitCode!,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          report.address,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            AkarSvgIcon(
                              AkarIconName.mapPin,
                              color: colors.primaryDark,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                IncineratorUiHelpers.formatCoordinates(
                                  report.latitude,
                                  report.longitude,
                                ),
                                style: AppTextStyles.caption.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () =>
                                  _openInMaps(report.latitude, report.longitude),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(48, 36),
                                foregroundColor: colors.primaryDark,
                              ),
                              child: const Text('Buka Peta'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (report.attachments.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Bukti Foto / Video',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 86,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: report.attachments.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final att = report.attachments[index];
                          return GestureDetector(
                            onTap: () {
                              if (att.url.startsWith('demo://')) return;
                              if (att.isVideo) {
                                FullscreenVideoViewer.show(
                                  context,
                                  pathOrUrl: att.url,
                                );
                              } else {
                                FullscreenImageViewer.show(
                                  context,
                                  imagePathOrUrl: att.url,
                                );
                              }
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 86,
                                height: 86,
                                color: colors.surfaceElevated,
                                child: att.isVideo
                                    ? Center(
                                        child: AkarSvgIcon(
                                          AkarIconName.play,
                                          color: colors.primaryDark,
                                          size: 28,
                                        ),
                                      )
                                    : att.url.startsWith('http')
                                    ? AppNetworkImage(
                                        imageUrl: att.url,
                                        width: 86,
                                        height: 86,
                                        fit: BoxFit.cover,
                                      )
                                    : Center(
                                        child: AkarSvgIcon(
                                          AkarIconName.gallery,
                                          color: colors.primaryDark,
                                          size: 28,
                                        ),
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

            // 3. Admin Response Callout Card
            if (adminResponse.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: report.status == IncineratorReportStatus.rejected
                      ? colors.errorLight
                      : colors.primaryLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: report.status == IncineratorReportStatus.rejected
                        ? colors.errorBorder
                        : colors.primaryBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.status == IncineratorReportStatus.rejected
                          ? 'Alasan Penolakan'
                          : 'Tanggapan Admin',
                      style: AppTextStyles.labelLarge.copyWith(
                        color: report.status == IncineratorReportStatus.rejected
                            ? colors.errorDark
                            : colors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      adminResponse,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 14),
            // 4. Status Progress Stepper & Timeline
            IncineratorStatusStepper(
              status: report.status,
              history: report.statusHistory,
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color background;
  final Color border;
  final Color foreground;

  const _Pill({
    required this.label,
    required this.background,
    required this.border,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
          fontSize: 11,
        ),
      ),
    );
  }
}
