import 'dart:async';
import 'dart:io';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/network/dio_client.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/fullscreen_image_viewer.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_complaint_bloc/pip_complaint_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_complaint_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman detail tiket Pengaduan & Bantuan PIP (Screen 19):
/// mengikuti struktur [ComplaintDetailPage] (Banner Status -> Rincian Pengaduan ->
/// Tanggapan Resmi Tim Layanan PIP -> Perkembangan Status dengan Stepper 3 tahap & Timeline).
class PipComplaintDetailPage extends StatefulWidget {
  final PipComplaintTicket ticket;

  const PipComplaintDetailPage({super.key, required this.ticket});

  @override
  State<PipComplaintDetailPage> createState() => _PipComplaintDetailPageState();
}

class _PipComplaintDetailPageState extends State<PipComplaintDetailPage> {
  PipComplaintBloc? _maybeBloc(BuildContext context) {
    try {
      return context.read<PipComplaintBloc>();
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final id = widget.ticket.id.trim();
      if (id.isEmpty) return;
      _maybeBloc(context)?.add(LoadPipComplaintDetailEvent(id));
    });
  }

  Future<void> _refreshDetail(PipComplaintBloc bloc) async {
    final id = widget.ticket.id.trim();
    if (id.isEmpty) return;
    final done = Completer<void>();
    bloc.add(LoadPipComplaintDetailEvent(id, completer: done));
    await done.future;
  }

  Map<String, String>? _apiAuthHeaders(String url) {
    final uri = Uri.tryParse(url);
    final base = Uri.tryParse(ApiConstants.baseUrl);
    if (uri == null || base == null || uri.host != base.host) return null;
    final auth = DioClient.instance.options.headers['Authorization'];
    return auth is String && auth.isNotEmpty ? {'Authorization': auth} : null;
  }

  @override
  Widget build(BuildContext context) {
    final bloc = _maybeBloc(context);
    if (bloc == null) {
      return _buildScaffold(context, widget.ticket, bloc: null);
    }

    return BlocBuilder<PipComplaintBloc, PipComplaintState>(
      bloc: bloc,
      builder: (context, state) {
        final liveTicket =
            state is PipComplaintLoaded &&
                state.selectedDetail != null &&
                widget.ticket.id.isNotEmpty &&
                state.selectedDetail!.id == widget.ticket.id
            ? state.selectedDetail!
            : widget.ticket;
        return _buildScaffold(context, liveTicket, bloc: bloc);
      },
    );
  }

  Widget _buildScaffold(
    BuildContext context,
    PipComplaintTicket ticket, {
    required PipComplaintBloc? bloc,
  }) {
    final colors = context.appColors;
    final hasStudent =
        ticket.studentSummary != null &&
        ticket.studentSummary!.trim().isNotEmpty;
    final hasPhone = ticket.phoneNumber.trim().isNotEmpty;
    final hasAttachment =
        ticket.attachmentPath != null &&
        ticket.attachmentPath!.trim().isNotEmpty;
    final hasAdminReply =
        ticket.adminReply != null && ticket.adminReply!.trim().isNotEmpty;

    final scrollBody = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PipStatusBanner(status: ticket.status),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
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
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceElevated,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: colors.border),
                        ),
                        child: Text(
                          ticket.ticketCode,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelMedium.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.successLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AkarSvgIcon(
                              PipComplaintCard.iconForCategory(ticket.category),
                              style: AkarIconStyle.bulk,
                              size: 14,
                              color: colors.success,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                ticket.category.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.labelMedium.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: colors.success,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  ticket.title,
                  style: AppTextStyles.titleLarge.copyWith(
                    fontSize: 18.5,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                    height: 1.28,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: colors.textMuted,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        ticket.createdAtLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          fontSize: 12,
                          color: colors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                if (hasStudent || hasPhone) ...[
                  const SizedBox(height: 14),
                  Divider(height: 1, color: colors.divider),
                  const SizedBox(height: 14),
                  if (hasStudent)
                    _DetailInfoRow(
                      icon: AkarSvgIcon(
                        AkarIconName.dataSiswa,
                        style: AkarIconStyle.bulk,
                        size: 20,
                        color: colors.primaryDark,
                      ),
                      label: 'Data Siswa Terkait',
                      value: ticket.studentSummary!.trim(),
                    ),
                  if (hasStudent && hasPhone) const SizedBox(height: 10),
                  if (hasPhone)
                    _DetailInfoRow(
                      icon: AkarSvgIcon(
                        AkarIconName.phone,
                        style: AkarIconStyle.bulk,
                        size: 18,
                        color: colors.primaryDark,
                      ),
                      label: 'Nomor HP / WhatsApp',
                      value: ticket.phoneNumber.trim(),
                    ),
                ],
                const SizedBox(height: 14),
                Divider(height: 1, color: colors.divider),
                const SizedBox(height: 14),
                Text(
                  'Deskripsi Pengaduan',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  ticket.description,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 13.5,
                    color: colors.textSecondary,
                    height: 1.45,
                  ),
                ),
                if (hasAttachment) ...[
                  const SizedBox(height: 14),
                  Divider(height: 1, color: colors.divider),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Lampiran Foto',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '1 media',
                        style: AppTextStyles.bodySmall.copyWith(
                          fontSize: 12,
                          color: colors.textHint,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildAttachmentThumbnail(context, colors, ticket),
                ],
              ],
            ),
          ),
          if (hasAdminReply) ...[
            const SizedBox(height: 16),
            _AdminReplyCard(
              reply: ticket.adminReply!.trim(),
              replyAtLabel: ticket.adminReplyAtLabel,
            ),
          ],
          const SizedBox(height: 16),
          _PipProgressCard(ticket: ticket),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppPageBar(title: 'Detail Pengaduan'),
      body: bloc != null && widget.ticket.id.trim().isNotEmpty
          ? RefreshIndicator(
              color: colors.primary,
              onRefresh: () => _refreshDetail(bloc),
              child: scrollBody,
            )
          : scrollBody,
    );
  }

  Widget _buildAttachmentThumbnail(
    BuildContext context,
    AppColorScheme colors,
    PipComplaintTicket ticket,
  ) {
    final path = ticket.attachmentPath!.trim();
    final fileName = ticket.displayAttachmentName;
    final headers = ticket.hasRemoteAttachment ? _apiAuthHeaders(path) : null;

    Widget content;
    if (ticket.hasRemoteAttachment) {
      content = AppNetworkImage(
        imageUrl: path,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        httpHeaders: headers,
        errorWidget: (_, _, _) => _buildAttachmentFallback(colors, fileName),
      );
    } else {
      final file = File(path);
      if (file.existsSync()) {
        content = AppLocalImage(
          path: file.path,
          width: 100,
          height: 100,
          fit: BoxFit.cover,
          cacheWidth: 300,
          cacheHeight: 300,
          errorBuilder: (_, _, _) => _buildAttachmentFallback(colors, fileName),
        );
      } else {
        content = _buildAttachmentFallback(colors, fileName);
      }
    }

    return GestureDetector(
      onTap: () => FullscreenImageViewer.show(
        context,
        imagePathOrUrl: path,
        title: fileName,
        httpHeaders: headers,
      ),
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Stack(
            fit: StackFit.expand,
            children: [
              content,
              Positioned(
                right: 6,
                bottom: 6,
                child: Builder(
                  builder: (_) {
                    const badgeBg = Colors.black; // media-overlay
                    const badgeFg = Colors.white; // media-overlay
                    return Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: badgeBg.withAlpha(140),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.fullscreen_rounded,
                        color: badgeFg,
                        size: 16,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttachmentFallback(AppColorScheme colors, String fileName) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 18),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          AkarSvgIcon(
            AkarIconName.gallery,
            style: AkarIconStyle.bulk,
            size: 22,
            color: colors.textMuted,
          ),
          const SizedBox(height: 4),
          Flexible(
            child: Text(
              fileName,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 9.5,
                fontWeight: FontWeight.w500,
                color: colors.textMuted,
                height: 1.15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PipStatusBanner extends StatelessWidget {
  final PipComplaintStatus status;

  const _PipStatusBanner({required this.status});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final iconName = switch (status) {
      PipComplaintStatus.terkirim => AkarIconName.send,
      PipComplaintStatus.diproses => AkarIconName.hourglass,
      PipComplaintStatus.selesai => AkarIconName.cekStatus,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primaryLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.primaryBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: colors.primaryBorder),
            ),
            child: AkarSvgIcon(
              iconName,
              style: AkarIconStyle.bulk,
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
                  'Status Pengaduan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontSize: 11,
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  status.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colors.primaryDark,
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

class _DetailInfoRow extends StatelessWidget {
  final Widget icon;
  final String label;
  final String value;

  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        icon,
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.labelSmall.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: colors.textHint,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: 13,
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AdminReplyCard extends StatelessWidget {
  final String reply;
  final String? replyAtLabel;

  const _AdminReplyCard({required this.reply, this.replyAtLabel});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primaryLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.primaryBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colors.primaryBorder),
                ),
                child: AkarSvgIcon(
                  AkarIconName.shield,
                  style: AkarIconStyle.bulk,
                  size: 20,
                  color: colors.primaryDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tim Layanan PIP',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: colors.primaryDark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (replyAtLabel != null && replyAtLabel!.trim().isNotEmpty)
                      Text(
                        replyAtLabel!.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            reply,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textPrimary,
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _PipProgressCard extends StatelessWidget {
  final PipComplaintTicket ticket;

  const _PipProgressCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final reachedSteps = ticket.timeline
        .where((step) => step.isCompleted || step.isActive)
        .toList(growable: false);
    final historyEntries =
        (reachedSteps.isNotEmpty ? reachedSteps : ticket.timeline).reversed
            .toList(growable: false);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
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
          Text(
            'Perkembangan Status Pengaduan',
            style: AppTextStyles.titleMedium.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _PipStatusProgressStepper(status: ticket.status),
          for (var i = 0; i < historyEntries.length; i++)
            _PipHistoryTimelineRow(
              step: historyEntries[i],
              isLatest: i == 0,
              isLast: i == historyEntries.length - 1,
            ),
        ],
      ),
    );
  }
}

class _PipStatusProgressStepper extends StatelessWidget {
  final PipComplaintStatus status;

  const _PipStatusProgressStepper({required this.status});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final activeStep = switch (status) {
      PipComplaintStatus.terkirim => 0,
      PipComplaintStatus.diproses => 1,
      PipComplaintStatus.selesai => 2,
    };
    const labels = ['Terkirim', 'Diproses', 'Selesai'];

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: colors.primaryLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.primaryBorder),
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(3, (index) {
              final isCompleted = index < activeStep;
              final isCurrent = index == activeStep;

              final Color circleColor;
              final Color iconColor;
              final IconData stepIcon;

              if (isCompleted) {
                circleColor = colors.primary;
                iconColor = colors.onPrimary;
                stepIcon = Icons.check_rounded;
              } else if (isCurrent) {
                circleColor = colors.primary;
                iconColor = colors.onPrimary;
                stepIcon = switch (index) {
                  0 => Icons.send_rounded,
                  1 => Icons.hourglass_top_rounded,
                  _ => Icons.check_circle_rounded,
                };
              } else {
                circleColor = colors.borderStrong;
                iconColor = colors.textSecondary;
                stepIcon = switch (index) {
                  0 => Icons.send_rounded,
                  1 => Icons.hourglass_top_rounded,
                  _ => Icons.check_circle_outline_rounded,
                };
              }

              return Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: index == 0
                          ? const SizedBox.shrink()
                          : Container(
                              height: 2,
                              margin: const EdgeInsets.only(right: 6),
                              color: index <= activeStep
                                  ? colors.primary
                                  : colors.borderStrong,
                            ),
                    ),
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: circleColor,
                        shape: BoxShape.circle,
                        boxShadow: isCurrent
                            ? [
                                BoxShadow(
                                  color: circleColor.withAlpha(80),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(stepIcon, size: 15, color: iconColor),
                    ),
                    Expanded(
                      child: index == 2
                          ? const SizedBox.shrink()
                          : Container(
                              height: 2,
                              margin: const EdgeInsets.only(left: 6),
                              color: index < activeStep
                                  ? colors.primary
                                  : colors.borderStrong,
                            ),
                    ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(3, (index) {
              final isReached = index <= activeStep;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        labels[index],
                        maxLines: 1,
                        softWrap: false,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.labelSmall.copyWith(
                          fontSize: 10.5,
                          letterSpacing: 0,
                          fontWeight: isReached
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isReached
                              ? colors.textPrimary
                              : colors.textSecondary,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _PipHistoryTimelineRow extends StatelessWidget {
  final PipComplaintTimelineStep step;
  final bool isLatest;
  final bool isLast;

  const _PipHistoryTimelineRow({
    required this.step,
    required this.isLatest,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final parts = step.timeLabel
        .split('·')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
    final primaryTime = parts.isNotEmpty ? parts.first : step.timeLabel;
    final secondaryTime = parts.length > 1 ? parts.sublist(1).join(' · ') : null;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 78,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  primaryTime,
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall.copyWith(
                    fontSize: 11.5,
                    fontWeight: isLatest ? FontWeight.w700 : FontWeight.w600,
                    color: isLatest ? colors.textPrimary : colors.textSecondary,
                  ),
                ),
                if (secondaryTime != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    secondaryTime,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall.copyWith(
                      fontSize: 11,
                      color: colors.textHint,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: isLatest ? colors.primary : colors.borderStrong,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.surface, width: 2.5),
                    boxShadow: isLatest
                        ? [
                            BoxShadow(
                              color: colors.primary.withAlpha(90),
                              blurRadius: 6,
                            ),
                          ]
                        : null,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      color: colors.divider,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontSize: 13,
                      fontWeight: isLatest ? FontWeight.w700 : FontWeight.w500,
                      color: isLatest
                          ? colors.textPrimary
                          : colors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                  if (step.subtitle.trim().isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      step.subtitle,
                      style: AppTextStyles.bodySmall.copyWith(
                        fontSize: 12,
                        color: isLatest
                            ? colors.textSecondary
                            : colors.textMuted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
