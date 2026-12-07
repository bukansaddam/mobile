import 'dart:async';
import 'dart:io';

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/fullscreen_image_viewer.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_complaint_bloc/pip_complaint_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman detail tiket Pengaduan & Bantuan PIP (Screen 19):
/// rincian tiket, tanggapan resmi Tim Layanan PIP, dan timeline 3 tahap penanganan.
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
    final (statusFg, statusBg) = switch (ticket.status) {
      PipComplaintStatus.terkirim => (colors.info, colors.infoLight),
      PipComplaintStatus.diproses => (colors.warningDark, colors.warningLight),
      PipComplaintStatus.selesai => (colors.success, colors.successLight),
    };

    final scrollBody = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          ticket.ticketCode,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelLarge.copyWith(
                            color: colors.primaryDark,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      JagaStatusBadge(
                        label: ticket.status.label,
                        foregroundColor: statusFg,
                        backgroundColor: statusBg,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ticket.title,
                    style: AppTextStyles.titleMedium.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      JagaStatusBadge(
                        label: ticket.category.label,
                        foregroundColor: colors.textSecondary,
                        backgroundColor: colors.surfaceVariant,
                      ),
                      Text(
                        ticket.createdAtLabel,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    ticket.description,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: colors.textSecondary,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                  if (ticket.studentSummary != null &&
                      ticket.studentSummary!.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceVariant,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: colors.border),
                      ),
                      child: Row(
                        children: [
                          AkarSvgIcon(
                            AkarIconName.dataSiswa,
                            style: AkarIconStyle.bulk,
                            size: 16,
                            color: colors.primaryDark,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ticket.studentSummary!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (ticket.attachmentPath != null &&
                      ticket.attachmentPath!.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    InkWell(
                      onTap: () => FullscreenImageViewer.show(
                        context,
                        imagePathOrUrl: ticket.attachmentPath!.trim(),
                        title: ticket.displayAttachmentName,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.border),
                        ),
                        child: Row(
                          children: [
                            _buildAttachmentThumb(colors, ticket),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ticket.displayAttachmentName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.labelMedium.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Lampiran bukti pelapor · Ketuk untuk lihat',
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
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (ticket.adminReply != null &&
                ticket.adminReply!.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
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
                              if (ticket.adminReplyAtLabel != null)
                                Text(
                                  ticket.adminReplyAtLabel!,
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
                      ticket.adminReply!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textPrimary,
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Container(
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
                    'Progres Penanganan',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: colors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < ticket.timeline.length; i++)
                    _ComplaintTimelineRow(
                      step: ticket.timeline[i],
                      isLast: i == ticket.timeline.length - 1,
                    ),
                ],
              ),
            ),
          ],
        ),
      );

    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppPageBar(title: 'Detail Pengaduan'),
      body: bloc != null && widget.ticket.id.trim().isNotEmpty
          ? RefreshIndicator(
              onRefresh: () => _refreshDetail(bloc),
              child: scrollBody,
            )
          : scrollBody,
    );
  }

  Widget _buildAttachmentThumb(
    AppColorScheme colors,
    PipComplaintTicket ticket,
  ) {
    final path = ticket.attachmentPath!.trim();
    if (ticket.hasRemoteAttachment) {
      return AppNetworkImage(
        imageUrl: path,
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        borderRadius: BorderRadius.circular(8),
        errorWidget: (_, _, _) => AkarSvgIcon(
          AkarIconName.dokumen,
          style: AkarIconStyle.bulk,
          size: 22,
          color: colors.primaryDark,
        ),
      );
    }
    final file = File(path);
    if (file.existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          file,
          width: 40,
          height: 40,
          fit: BoxFit.cover,
          cacheWidth: 120,
          cacheHeight: 120,
          errorBuilder: (_, _, _) => AkarSvgIcon(
            AkarIconName.dokumen,
            style: AkarIconStyle.bulk,
            size: 22,
            color: colors.primaryDark,
          ),
        ),
      );
    }
    return AkarSvgIcon(
      AkarIconName.dokumen,
      style: AkarIconStyle.bulk,
      size: 22,
      color: colors.primaryDark,
    );
  }
}

class _ComplaintTimelineRow extends StatelessWidget {
  final PipComplaintTimelineStep step;
  final bool isLast;

  const _ComplaintTimelineRow({required this.step, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final Widget node;
    final Color lineColor;

    if (step.isCompleted) {
      node = AkarSvgIcon(
        AkarIconName.cekStatus,
        style: AkarIconStyle.bold,
        size: 22,
        color: colors.success,
        cutoutColor: colors.onPrimary,
      );
      lineColor = colors.success;
    } else if (step.isActive) {
      node = Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.warningLight,
          shape: BoxShape.circle,
          border: Border.all(color: colors.warningDark, width: 2),
        ),
        child: Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: colors.warningDark,
            shape: BoxShape.circle,
          ),
        ),
      );
      lineColor = colors.border;
    } else {
      node = Container(
        width: 22,
        height: 22,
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
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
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
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          step.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelLarge.copyWith(
                            color: step.isCompleted || step.isActive
                                ? colors.textPrimary
                                : colors.textSecondary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        step.timeLabel,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    step.subtitle,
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
