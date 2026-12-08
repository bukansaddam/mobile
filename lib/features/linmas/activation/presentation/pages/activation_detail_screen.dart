import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/network/dio_client.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/utils/report_mutation_policy.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_bar_circle_button.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/fullscreen_image_viewer.dart';
import 'package:akar/core/widgets/fullscreen_video_viewer.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/features/linmas/activation/data/models/pending_activation_report_model.dart';
import 'package:akar/features/linmas/activation/domain/entities/activation_submission_entity.dart';
import 'package:akar/features/linmas/activation/presentation/pages/camera_capture_screen.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/app_dialogs.dart';
import 'package:akar/features/linmas/activation/domain/entities/activation_activity.dart';
import 'package:akar/features/linmas/activation/presentation/extensions/activation_activity_ui_extension.dart';
import 'package:akar/features/linmas/activation/presentation/bloc/activation_bloc/activation_bloc.dart';
import 'package:akar/features/linmas/activation/presentation/widgets/activation_detail_modal.dart';
import 'package:akar/features/linmas/activation/presentation/widgets/add_report_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:akar/core/utils/data_masking_utils.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class ActivationDetailScreen extends StatefulWidget {
  final String activityId;
  final bool autoShowInfo;

  const ActivationDetailScreen({
    super.key,
    required this.activityId,
    this.autoShowInfo = false,
  });

  @override
  State<ActivationDetailScreen> createState() => _ActivationDetailScreenState();
}

class _ActivationDetailScreenState extends State<ActivationDetailScreen> {
  bool _infoShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ActivationBloc>().add(
        LoadActivationSubmissionsEvent(participantId: widget.activityId),
      );

      if (widget.autoShowInfo && !_infoShown) {
        _infoShown = true;
        final activity = context.read<ActivationBloc>().state.getActivityById(
          widget.activityId,
        );
        if (activity != null) {
          ActivationDetailModal.show(context, activity);
        }
      }
    });
  }

  Future<void> _startSubmission(
    BuildContext context,
    ActivationActivity activity,
  ) async {
    final colors = context.appColors;
    final isVideo = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.borderStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Pilih Jenis Bukti',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Maksimal 5 lampiran: 1 video dan sisanya foto',
              style: TextStyle(fontSize: 12, color: colors.textSecondary),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: AkarSvgIcon(
                AkarIconName.camera,
                color: colors.primary,
                size: 22,
              ),
              title: Text(
                'Ambil Foto',
                style: TextStyle(color: colors.textPrimary),
              ),
              onTap: () => Navigator.pop(sheetContext, false),
            ),
            ListTile(
              leading: AkarSvgIcon(
                AkarIconName.video,
                color: colors.primary,
                size: 22,
              ),
              title: Text(
                'Ambil Video (Maksimal 1 Menit)',
                style: TextStyle(color: colors.textPrimary),
              ),
              onTap: () => Navigator.pop(sheetContext, true),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (isVideo == null || !context.mounted) return;

    final path = isVideo
        ? await CameraCaptureScreen.openVideo(context)
        : await CameraCaptureScreen.open(context);
    if (path != null && context.mounted) {
      AddReportBottomSheet.show(
        context,
        activity: activity,
        initialAttachmentPath: path,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return BlocBuilder<ActivationBloc, ActivationState>(
      builder: (context, state) {
        final activity = state.getActivityById(widget.activityId);

        if (activity == null) {
          return Scaffold(
            backgroundColor: colors.background,
            appBar: const AppPageBar(title: 'Detail Kegiatan'),
            body: Center(
              child: Text(
                'Kegiatan tidak ditemukan',
                style: TextStyle(color: colors.textPrimary),
              ),
            ),
          );
        }

        final isOngoing = activity.status == ActivationStatus.sedangBerjalan;

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppPageBar(
            title: 'Detail Kegiatan',
            actions: [
              AppBarCircleButton(
                icon: AkarIconName.info,
                iconColor: colors.primaryDark,
                tooltip: 'Informasi Ringkasan Kegiatan',
                onPressed: () => ActivationDetailModal.show(context, activity),
              ),
            ],
          ),
          bottomNavigationBar: isOngoing
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: colors.shadow.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => _startSubmission(context, activity),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                        ),
                        child: Text(
                          'Buat Laporan',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : null,
          body: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 16.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderSection(activity),
                const SizedBox(height: 16),

                _buildDeadlineSection(activity),
                const SizedBox(height: 20),

                _buildOwnerSection(activity),
                const SizedBox(height: 20),

                _buildAddressSection(activity),
                const SizedBox(height: 24),

                _buildReportsSection(context, state, activity),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderSection(ActivationActivity activity) {
    final colors = context.appColors;
    final categoryColor = activity.category.resolveColor(colors);
    final statusColor = activity.status.resolveColor(colors);
    final statusBgColor = activity.status.resolveBackgroundColor(colors);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Judul Kegiatan',
          style: AppTextStyles.labelMedium.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          activity.title,
          style: AppTextStyles.headlineMedium.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: categoryColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AkarSvgIcon(
                    activity.category.icon,
                    size: 14,
                    color: categoryColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    activity.category.label,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: categoryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusBgColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: statusColor.withValues(alpha: 0.3)),
              ),
              child: Text(
                activity.status.label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDeadlineSection(ActivationActivity activity) {
    final colors = context.appColors;
    final dateFormat = DateFormat('dd MMM yyyy');
    final startDateStr = dateFormat.format(activity.startDate);
    final endDateStr = dateFormat.format(activity.endDate);
    final statusColor = activity.status.resolveColor(colors);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tenggat Waktu',
          style: AppTextStyles.labelMedium.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                AkarSvgIcon(
                  AkarIconName.play,
                  size: 15,
                  color: colors.textMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  startDateStr,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                AkarSvgIcon(
                  AkarIconName.calendar,
                  size: 15,
                  color: colors.textMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  endDateStr,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: activity.deadlineProgressPercentage,
            minHeight: 10,
            backgroundColor: colors.border,
            valueColor: AlwaysStoppedAnimation<Color>(
              activity.deadlineProgressPercentage >= 0.9
                  ? colors.warning
                  : statusColor,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openWhatsApp(
    BuildContext context,
    String rawPhone,
    String ownerName,
  ) async {
    String cleanPhone = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanPhone.startsWith('0')) {
      cleanPhone = '62${cleanPhone.substring(1)}';
    }

    final Uri appUri = Uri.parse('whatsapp://send?phone=$cleanPhone');
    final Uri shortWebUri = Uri.parse('https://wa.me/$cleanPhone');
    final Uri webUri = Uri.parse(
      'https://api.whatsapp.com/send?phone=$cleanPhone',
    );

    bool launched = false;

    try {
      if (await canLaunchUrl(appUri)) {
        launched = await launchUrl(
          appUri,
          mode: LaunchMode.externalNonBrowserApplication,
        );
      }
    } catch (_) {}

    if (!launched) {
      try {
        launched = await launchUrl(
          shortWebUri,
          mode: LaunchMode.externalApplication,
        );
      } catch (_) {}
    }

    if (!launched) {
      try {
        launched = await launchUrl(webUri, mode: LaunchMode.platformDefault);
      } catch (_) {}
    }

    if (!launched && context.mounted) {
      final colors = context.appColors;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal membuka WhatsApp untuk nomor $rawPhone',
            style: TextStyle(color: colors.onErrorSolid),
          ),
          backgroundColor: colors.errorSolid,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildOwnerSection(ActivationActivity activity) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PJ / Penanggung Jawab',
          style: AppTextStyles.labelMedium.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: colors.primary.withValues(alpha: 0.15),
              child: AkarSvgIcon(
                AkarIconName.person,
                style: AkarIconStyle.bold,
                color: colors.primary,
                cutoutColor: colors.primaryLight,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.ownerName,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  InkWell(
                    onTap: () => _openWhatsApp(
                      context,
                      activity.ownerPhone,
                      activity.ownerName,
                    ),
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            activity.ownerPhone,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: colors.textMuted,
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.emerald.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AkarSvgIcon(
                                  AkarIconName.chat,
                                  style: AkarIconStyle.bold,
                                  size: 10,
                                  color: colors.emerald,
                                  cutoutColor: colors.surface,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'Chat WA',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: colors.emerald,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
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
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAddressSection(ActivationActivity activity) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Wilayah Penugasan',
          style: AppTextStyles.labelMedium.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AkarSvgIcon(
              AkarIconName.mapPin,
              color: colors.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                activity.address,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w500,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReportsSection(
    BuildContext context,
    ActivationState state,
    ActivationActivity activity,
  ) {
    final colors = context.appColors;
    final timeFormat = DateFormat('dd MMM yyyy, HH:mm');
    final pendingReports = state.pendingReports
        .where((report) => report.participantId == activity.id)
        .toList();
    final isLoadingReports = state.isLoadingSubmissions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Bukti Laporan Foto',
              style: AppTextStyles.titleLarge.copyWith(
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
                fontSize: 18,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${activity.completedSteps}/${activity.totalSteps} Laporan',
                style: AppTextStyles.labelSmall.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        if (pendingReports.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                AkarSvgIcon(
                  AkarIconName.cloudOff,
                  size: 14,
                  color: colors.warning,
                ),
                const SizedBox(width: 4),
                Text(
                  '${pendingReports.length} laporan belum terkirim',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: colors.warning,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        if (isLoadingReports &&
            activity.reports.isEmpty &&
            pendingReports.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            child: const Center(child: CircularProgressIndicator()),
          )
        else if (activity.reports.isEmpty && pendingReports.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              children: [
                AkarSvgIcon(
                  AkarIconName.gallery,
                  style: AkarIconStyle.bulk,
                  size: 48,
                  color: colors.textHint,
                ),
                const SizedBox(height: 10),
                Text(
                  'Belum Ada Bukti Laporan',
                  style: AppTextStyles.headlineSmall.copyWith(
                    fontSize: 15,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Klik tombol di bawah untuk mengunggah foto bukti kegiatan.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemCount: pendingReports.length + activity.reports.length,
            itemBuilder: (context, idx) {
              if (idx < pendingReports.length) {
                return _buildPendingReportCard(pendingReports[idx], timeFormat);
              }
              final report = activity.reports[idx - pendingReports.length];
              return _buildReportCard(
                context,
                state,
                report,
                activity,
                timeFormat,
              );
            },
          ),
      ],
    );
  }

  Widget _buildPendingReportCard(
    PendingActivationReportModel pendingReport,
    DateFormat timeFormat,
  ) {
    final colors = context.appColors;
    const mediaBg = Color(0xFF1E293B); // media-overlay
    const mediaFg = Color(0xFFFFFFFF); // media-overlay
    final firstAttachment = pendingReport.attachmentPaths.first;
    final isVideo = FileSecurityUtils.isVideoPath(firstAttachment);
    final isSyncing = context.read<ActivationBloc>().state.isSyncingPending;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: colors.warning.withValues(alpha: 0.5)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _showPendingPreview(pendingReport),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: isVideo
                            ? Container(
                                color: mediaBg,
                                child: const Center(
                                  child: AkarSvgIcon(
                                    AkarIconName.play,
                                    style: AkarIconStyle.bold,
                                    color: mediaFg,
                                    cutoutColor: mediaBg,
                                    size: 36,
                                  ),
                                ),
                              )
                            : AppLocalImage(
                                path: firstAttachment,
                                fit: BoxFit.cover,
                                cacheWidth: 400,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      color: colors.border,
                                      alignment: Alignment.center,
                                      child: AkarSvgIcon(
                                        AkarIconName.brokenImage,
                                        color: colors.textMuted,
                                        size: 24,
                                      ),
                                    ),
                              ),
                      ),
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.warning,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Belum terkirim',
                            style: TextStyle(
                              color: colors.isDark
                                  ? colors.onSecondary
                                  : colors.textPrimary,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        timeFormat.format(pendingReport.createdAt),
                        style: AppTextStyles.labelSmall.copyWith(
                          fontSize: 10,
                          color: colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (pendingReport.receiverName != null &&
                          pendingReport.receiverName!.isNotEmpty)
                        Text(
                          'Penerima: ${pendingReport.receiverName}',
                          style: AppTextStyles.labelSmall.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      else if (pendingReport.notes != null &&
                          pendingReport.notes!.isNotEmpty)
                        Text(
                          pendingReport.notes!,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: colors.textPrimary,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (pendingReport.lastError != null)
                        Text(
                          pendingReport.lastError!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 9, color: colors.error),
                        ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 30,
                              child: ElevatedButton(
                                onPressed: isSyncing
                                    ? null
                                    : () => context.read<ActivationBloc>().add(
                                        SyncPendingReportsEvent(
                                          reportId: pendingReport.id,
                                        ),
                                      ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colors.primary,
                                  foregroundColor: colors.onPrimary,
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 30),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text(
                                  'Kirim ulang',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: colors.onPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 34,
                            height: 30,
                            child: OutlinedButton(
                              onPressed: isSyncing
                                  ? null
                                  : () => _confirmDeletePending(pendingReport),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 30),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                                side: BorderSide(color: colors.error),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: AkarSvgIcon(
                                AkarIconName.delete,
                                size: 16,
                                color: colors.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDeletePending(
    PendingActivationReportModel report,
  ) async {
    final confirmed = await AppDialogs.showConfirmation(
      context,
      title: 'Hapus laporan?',
      message:
          'Laporan "${report.activityTitle}" akan dihapus dari perangkat '
          'dan tidak akan pernah terkirim.',
      confirmText: 'Hapus',
      cancelText: 'Batal',
      isDestructive: true,
      icon: AkarIconName.delete,
    );

    if (confirmed && mounted) {
      context.read<ActivationBloc>().add(DeletePendingReportEvent(report.id));
    }
  }

  void _showPendingPreview(PendingActivationReportModel report) {
    final colors = context.appColors;
    const mediaBg = Color(0xFF1E293B); // media-overlay
    const mediaFg = Color(0xFFFFFFFF); // media-overlay
    final imagePaths = report.attachmentPaths
        .where((path) => !FileSecurityUtils.isVideoPath(path))
        .toList();

    if (report.attachmentPaths.length == 1 && imagePaths.isEmpty) {
      FullscreenVideoViewer.show(
        context,
        pathOrUrl: report.attachmentPaths.first,
        title: 'Video Bukti (Belum terkirim)',
      );
      return;
    }

    AppDialogs.showCustom<void>(
      context,
      padding: const EdgeInsets.all(20),
      builder: (dialogContext) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Laporan Belum Terkirim',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              DateFormat('dd MMMM yyyy, HH:mm').format(report.createdAt),
              style: TextStyle(fontSize: 11, color: colors.textSecondary),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 260,
              child: PageView.builder(
                itemCount: report.attachmentPaths.length,
                itemBuilder: (context, index) {
                  final path = report.attachmentPaths[index];
                  if (FileSecurityUtils.isVideoPath(path)) {
                    return GestureDetector(
                      onTap: () => FullscreenVideoViewer.show(
                        context,
                        pathOrUrl: path,
                        title: 'Video Bukti (Belum terkirim)',
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: mediaBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AkarSvgIcon(
                                AkarIconName.play,
                                style: AkarIconStyle.bold,
                                color: mediaFg,
                                cutoutColor: mediaBg,
                                size: 48,
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Putar video',
                                style: TextStyle(color: mediaFg, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return GestureDetector(
                    onTap: () {
                      final imageIndex = imagePaths.indexOf(path);
                      FullscreenImageViewer.show(
                        context,
                        imagePathOrUrl: path,
                        images: imagePaths,
                        initialIndex: imageIndex < 0 ? 0 : imageIndex,
                        title: 'Foto Laporan Bukti',
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AppLocalImage(
                        path: path,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: colors.border,
                          alignment: Alignment.center,
                          child: AkarSvgIcon(
                            AkarIconName.brokenImage,
                            color: colors.textMuted,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${report.attachmentPaths.length} lampiran',
              style: TextStyle(fontSize: 11, color: colors.textSecondary),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Tutup'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  ActivationSubmissionEntity _resolveSubmissionEntity(
    ActivationState state,
    ActivationActivity activity,
    ActivationReport report,
    int submissionId,
  ) {
    final existing = state
        .submissionsForParticipant(activity.id)
        .where((item) => item.id == submissionId);
    if (existing.isNotEmpty) return existing.first;

    return ActivationSubmissionEntity(
      id: submissionId,
      receiverNik: report.recipientNik,
      receiverName: report.recipientName,
      notes: report.notes,
      createdAt: report.submittedAt.toIso8601String(),
      attachments: [
        for (final url in report.photoUrls)
          ActivationAttachmentEntity(
            submissionId: submissionId,
            mimeType: 'image/jpeg',
            fileUrl: url,
          ),
        for (final url in report.videoUrls)
          ActivationAttachmentEntity(
            submissionId: submissionId,
            mimeType: 'video/mp4',
            fileUrl: url,
          ),
      ],
    );
  }

  Future<void> _confirmDeleteSubmission(
    BuildContext context, {
    required int participantId,
    required int submissionId,
  }) async {
    final confirmed = await AppDialogs.showConfirmation(
      context,
      title: 'Hapus laporan?',
      message: 'Laporan yang sudah dikirim akan dihapus secara permanen.',
      confirmText: 'Hapus',
      cancelText: 'Batal',
      isDestructive: true,
      icon: AkarIconName.delete,
    );

    if (!confirmed || !context.mounted) return;

    context.read<ActivationBloc>().add(
      DeleteActivationSubmissionApiEvent(
        participantId: participantId,
        submissionId: submissionId,
        onSuccess: () {
          if (!context.mounted) return;
          final colors = context.appColors;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Laporan berhasil dihapus',
                style: TextStyle(color: colors.onPrimary),
              ),
              backgroundColor: colors.primary,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        onError: (message) {
          if (!context.mounted) return;
          final colors = context.appColors;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                message,
                style: TextStyle(color: colors.onErrorSolid),
              ),
              backgroundColor: colors.errorSolid,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  Widget _buildReportCard(
    BuildContext context,
    ActivationState state,
    ActivationReport report,
    ActivationActivity activity,
    DateFormat timeFormat,
  ) {
    final colors = context.appColors;
    const mediaBg = Color(0xFF1E293B); // media-overlay
    const mediaFg = Color(0xFFFFFFFF); // media-overlay
    const mediaCountScrim = Color(0xBF000000); // media-overlay
    const mediaBadgeScrim = Color(0xB3000000); // media-overlay
    final participantId = int.tryParse(activity.id);
    final submissionId = int.tryParse(report.id);
    final canModify =
        ReportMutationPolicy.canModifyActivationStatus(activity.status) &&
        participantId != null &&
        participantId > 0 &&
        submissionId != null &&
        submissionId > 0;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: colors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              if (report.photoUrls.isEmpty && report.videoUrls.isNotEmpty) {
                FullscreenVideoViewer.show(
                  context,
                  pathOrUrl: report.videoUrls.first,
                  title: 'Video Laporan Bukti',
                  httpHeaders: _apiAuthHeaders(report.videoUrls.first),
                );
                return;
              }
              _showPhotoPreview(context, report, activity);
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: report.photoUrls.isNotEmpty
                            ? _buildReportImage(
                                report.photoUrl,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                color: mediaBg,
                                child: const Center(
                                  child: AkarSvgIcon(
                                    AkarIconName.play,
                                    style: AkarIconStyle.bold,
                                    color: mediaFg,
                                    cutoutColor: mediaBg,
                                    size: 36,
                                  ),
                                ),
                              ),
                      ),
                      if (report.photoUrls.length + report.videoUrls.length > 1)
                        Positioned(
                          top: 6,
                          left: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: mediaCountScrim,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                const AkarSvgIcon(
                                  AkarIconName.gallery,
                                  size: 10,
                                  color: mediaFg,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  report.videoUrls.isEmpty
                                      ? '${report.photoUrls.length} Foto'
                                      : '${report.photoUrls.length + report.videoUrls.length} Media',
                                  style: const TextStyle(
                                    color: mediaFg,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (report.latitude != 0 || report.longitude != 0)
                        Positioned(
                          left: 6,
                          bottom: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: mediaBadgeScrim,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              children: [
                                const AkarSvgIcon(
                                  AkarIconName.gps,
                                  size: 10,
                                  color: mediaFg,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '${report.latitude.toStringAsFixed(3)}, ${report.longitude.toStringAsFixed(3)}',
                                  style: const TextStyle(
                                    color: mediaFg,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (report.videoUrls.isNotEmpty &&
                          report.photoUrls.isNotEmpty)
                        Positioned(
                          right: 6,
                          bottom: 6,
                          child: GestureDetector(
                            onTap: () => FullscreenVideoViewer.show(
                              context,
                              pathOrUrl: report.videoUrls.first,
                              title: 'Video Laporan Bukti',
                              httpHeaders: _apiAuthHeaders(
                                report.videoUrls.first,
                              ),
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: mediaBadgeScrim,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Row(
                                children: [
                                  AkarSvgIcon(
                                    AkarIconName.play,
                                    style: AkarIconStyle.bold,
                                    size: 10,
                                    color: mediaFg,
                                    cutoutColor: mediaBg,
                                  ),
                                  SizedBox(width: 3),
                                  Text(
                                    'Video',
                                    style: TextStyle(
                                      color: mediaFg,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        timeFormat.format(report.submittedAt),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelSmall.copyWith(
                          fontSize: 10,
                          color: colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (report.recipientName != null) ...[
                        Text(
                          'Penerima: ${report.recipientName}',
                          style: AppTextStyles.labelSmall.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.textPrimary,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ] else if (report.notes != null) ...[
                        Text(
                          report.notes!,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: colors.textPrimary,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (canModify) ...[
                        const SizedBox(height: 2),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              tooltip: 'Edit',
                              onPressed: state.isMutatingSubmission
                                  ? null
                                  : () {
                                      final submission =
                                          _resolveSubmissionEntity(
                                            state,
                                            activity,
                                            report,
                                            submissionId,
                                          );
                                      AddReportBottomSheet.show(
                                        context,
                                        activity: activity,
                                        initialSubmission: submission,
                                      );
                                    },
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              padding: EdgeInsets.zero,
                              icon: AkarSvgIcon(
                                AkarIconName.edit,
                                size: 18,
                                color: colors.primary,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Hapus',
                              onPressed: state.isMutatingSubmission
                                  ? null
                                  : () => _confirmDeleteSubmission(
                                      context,
                                      participantId: participantId,
                                      submissionId: submissionId,
                                    ),
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              padding: EdgeInsets.zero,
                              icon: AkarSvgIcon(
                                AkarIconName.delete,
                                size: 18,
                                color: colors.error,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReportImage(
    String pathOrUrl, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
  }) {
    final colors = context.appColors;
    if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
      return AppNetworkImage(
        imageUrl: pathOrUrl,
        width: width,
        height: height,
        fit: fit,
        httpHeaders: _apiAuthHeaders(pathOrUrl),
        errorIcon: AkarIconName.brokenImage,
        backgroundColor: colors.border,
      );
    } else {
      return AppLocalImage(
        path: pathOrUrl,
        width: width,
        height: height,
        cacheWidth: width != null && width > 0 && width.isFinite
            ? (width * 3).toInt()
            : null,
        cacheHeight: height != null && height > 0 && height.isFinite
            ? (height * 3).toInt()
            : null,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => Container(
          color: colors.border,
          alignment: Alignment.center,
          child: AkarSvgIcon(
            AkarIconName.brokenImage,
            color: colors.textMuted,
            size: 24,
          ),
        ),
      );
    }
  }

  Map<String, String>? _apiAuthHeaders(String url) {
    final uri = Uri.tryParse(url);
    final base = Uri.tryParse(ApiConstants.baseUrl);
    if (uri == null || base == null || uri.host != base.host) return null;
    final auth = DioClient.instance.options.headers['Authorization'];
    return auth is String && auth.isNotEmpty ? {'Authorization': auth} : null;
  }

  void _showPhotoPreview(
    BuildContext context,
    ActivationReport report,
    ActivationActivity activity,
  ) {
    final colors = context.appColors;
    const mediaBg = Color(0xFF1E293B); // media-overlay
    const mediaFg = Color(0xFFFFFFFF); // media-overlay
    const mediaCounterScrim = Color(0xA6000000); // media-overlay
    const mediaActionScrim = Color(0xB3000000); // media-overlay
    final timeFormat = DateFormat('dd MMMM yyyy, HH:mm');
    final photoUrls = report.photoUrls;
    final mediaUrls = [...photoUrls, ...report.videoUrls];
    int selectedMediaIdx = 0;
    final PageController dialogPageController = PageController();

    bool isVideoIndex(int index) => index >= photoUrls.length;

    void openMedia(BuildContext context, int index) {
      final url = mediaUrls[index];
      if (isVideoIndex(index)) {
        FullscreenVideoViewer.show(
          context,
          pathOrUrl: url,
          title: 'Video Laporan Bukti',
          httpHeaders: _apiAuthHeaders(url),
        );
      } else {
        FullscreenImageViewer.show(
          context,
          imagePathOrUrl: url,
          images: photoUrls,
          initialIndex: index,
          title: 'Foto Laporan Bukti',
          httpHeaders: _apiAuthHeaders(url),
        );
      }
    }

    AppDialogs.showCustom<void>(
      context,
      padding: EdgeInsets.zero,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 230,
                    child: Stack(
                      children: [
                        PageView.builder(
                          controller: dialogPageController,
                          itemCount: mediaUrls.length,
                          onPageChanged: (idx) {
                            setDialogState(() {
                              selectedMediaIdx = idx;
                            });
                          },
                          itemBuilder: (context, idx) {
                            final url = mediaUrls[idx];
                            return GestureDetector(
                              onTap: () => openMedia(context, idx),
                              child: isVideoIndex(idx)
                                  ? Container(
                                      color: mediaBg,
                                      child: const Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            AkarSvgIcon(
                                              AkarIconName.play,
                                              style: AkarIconStyle.bold,
                                              color: mediaFg,
                                              cutoutColor: mediaBg,
                                              size: 48,
                                            ),
                                            SizedBox(height: 6),
                                            Text(
                                              'Putar video',
                                              style: TextStyle(
                                                color: mediaFg,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : _buildReportImage(
                                      url,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: 230,
                                    ),
                            );
                          },
                        ),
                        Positioned(
                          top: 12,
                          left: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: mediaCounterScrim,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${selectedMediaIdx + 1} / ${mediaUrls.length}',
                              style: const TextStyle(
                                color: mediaFg,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 12,
                          bottom: 10,
                          child: GestureDetector(
                            onTap: () => openMedia(context, selectedMediaIdx),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: mediaActionScrim,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AkarSvgIcon(
                                    isVideoIndex(selectedMediaIdx)
                                        ? AkarIconName.play
                                        : AkarIconName.fullscreen,
                                    color: mediaFg,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isVideoIndex(selectedMediaIdx)
                                        ? 'Putar'
                                        : 'Fullscreen',
                                    style: const TextStyle(
                                      color: mediaFg,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (mediaUrls.length > 1) ...[
                    Container(
                      height: 64,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      color: colors.surfaceElevated,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: mediaUrls.length,
                        itemBuilder: (context, idx) {
                          final isSelected = idx == selectedMediaIdx;
                          return GestureDetector(
                            onTap: () {
                              setDialogState(() {
                                selectedMediaIdx = idx;
                              });
                              dialogPageController.animateToPage(
                                idx,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? colors.primary
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: isVideoIndex(idx)
                                    ? Container(
                                        width: 48,
                                        height: 48,
                                        alignment: Alignment.center,
                                        color: mediaBg,
                                        child: const AkarSvgIcon(
                                          AkarIconName.play,
                                          style: AkarIconStyle.bold,
                                          color: mediaFg,
                                          cutoutColor: mediaBg,
                                          size: 20,
                                        ),
                                      )
                                    : _buildReportImage(
                                        mediaUrls[idx],
                                        width: 48,
                                        height: 48,
                                        fit: BoxFit.cover,
                                      ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          timeFormat.format(report.submittedAt),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        if (report.recipientName != null) ...[
                          Divider(height: 16, color: colors.divider),
                          Text(
                            'Nama Penerima: ${report.recipientName}',
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                          ),
                          if (report.recipientKk != null &&
                              report.recipientKk!.isNotEmpty)
                            Text(
                              'KK Penerima: ${DataMaskingUtils.maskNikOrKk(report.recipientKk)}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          if (report.recipientNik != null &&
                              report.recipientNik!.isNotEmpty)
                            Text(
                              'NIK Penerima: ${report.recipientNik!.trim()}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          if ((report.rt != null && report.rt!.isNotEmpty) ||
                              (report.rw != null && report.rw!.isNotEmpty) ||
                              (report.houseNumber != null &&
                                  report.houseNumber!.isNotEmpty))
                            Text(
                              'Alamat: RT ${report.rt ?? '-'} / RW ${report.rw ?? '-'} No. ${report.houseNumber ?? '-'}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                        ],
                        if (report.notes != null) ...[
                          Divider(height: 16, color: colors.divider),
                          Text(
                            'Catatan: ${report.notes}',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('Tutup'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    ).whenComplete(dialogPageController.dispose);
  }
}
