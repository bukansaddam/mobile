import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/network/dio_client.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/utils/report_mutation_policy.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_dialogs.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/fullscreen_image_viewer.dart';
import 'package:akar/core/widgets/fullscreen_video_viewer.dart';
import 'package:akar/core/widgets/state_views.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';
import 'package:akar/features/bansos/domain/validators/bansos_form_validators.dart';
import 'package:akar/features/bansos/presentation/bloc/bansos_bloc/bansos_bloc.dart';
import 'package:akar/features/bansos/presentation/pages/bansos_report_form_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class BansosDetailPage extends StatefulWidget {
  final int programId;

  const BansosDetailPage({super.key, required this.programId});

  @override
  State<BansosDetailPage> createState() => _BansosDetailPageState();
}

class _BansosDetailPageState extends State<BansosDetailPage> {
  String get _userId {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      return authState.user.id.toString();
    }
    return '';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<BansosBloc>().add(
        FetchBansosProgramDetailEvent(
          userId: _userId,
          programId: widget.programId,
        ),
      );
    });
  }

  void _openReportForm(
    BansosProgramEntity program, {
    BansosReceiptEntity? existingReceipt,
    bool isResubmit = false,
  }) {
    try {
      context.pushNamed(
        'bansosReportForm',
        pathParameters: {'programId': program.id.toString()},
        extra: BansosReportFormArgs(
          program: program,
          existingReceipt: existingReceipt,
          isResubmit: isResubmit,
        ),
      );
    } catch (_) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => BansosReportFormPage(
            program: program,
            existingReceipt: existingReceipt,
            isResubmit: isResubmit,
          ),
        ),
      );
    }
  }

  Future<void> _confirmDeleteServerReport(BansosReceiptEntity receipt) async {
    final confirmed = await AppDialogs.showConfirmation(
      context,
      title: 'Hapus Laporan Penerimaan?',
      message:
          'Laporan berstatus menunggu ini akan dihapus. Anda masih dapat mengirim laporan baru selama program aktif.',
      confirmText: 'Ya, Hapus',
      cancelText: 'Batal',
      isDestructive: true,
      icon: AkarIconName.delete,
    );
    if (confirmed && mounted) {
      context.read<BansosBloc>().add(
        DeleteBansosReceiptEvent(
          userId: _userId,
          programId: widget.programId,
          receiptId: receipt.id,
        ),
      );
    }
  }

  Future<void> _confirmCancelLocalQueue(OfflineQueueItem item) async {
    final confirmed = await AppDialogs.showConfirmation(
      context,
      title: 'Batalkan Antrean Laporan?',
      message: 'Laporan yang tersimpan di perangkat akan dihapus dari antrean.',
      confirmText: 'Ya, Batalkan',
      cancelText: 'Kembali',
      isDestructive: true,
      icon: AkarIconName.delete,
    );
    if (confirmed && mounted) {
      context.read<BansosBloc>().add(
        DeleteLocalQueuedBansosEvent(userId: _userId, queueItemId: item.id),
      );
    }
  }

  String _resolveUrl(String raw) {
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    if (raw.startsWith('/')) {
      final base = Uri.tryParse(ApiConstants.baseUrl);
      if (base != null) return base.resolve(raw).toString();
    }
    return raw;
  }

  Map<String, String>? _authHeaders(String url) {
    final uri = Uri.tryParse(url);
    final base = Uri.tryParse(ApiConstants.baseUrl);
    if (uri == null || base == null || uri.host != base.host) return null;
    final auth = DioClient.instance.options.headers['Authorization'];
    return auth is String && auth.isNotEmpty ? {'Authorization': auth} : null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return BlocConsumer<BansosBloc, BansosState>(
      listenWhen: (prev, curr) =>
          prev.submitStatus != curr.submitStatus ||
          prev.errorMessage != curr.errorMessage ||
          prev.actionMessage != curr.actionMessage,
      listener: (context, state) {
        if (state.submitStatus == BansosSubmitStatus.success &&
            state.actionMessage != null) {
          AppToast.showSuccess(context, message: state.actionMessage!);
          context.read<BansosBloc>().add(const ResetBansosSubmitStateEvent());
        } else if (state.submitStatus == BansosSubmitStatus.failure &&
            state.errorMessage != null) {
          AppToast.showError(context, message: state.errorMessage!);
          context.read<BansosBloc>().add(const ResetBansosSubmitStateEvent());
        }
      },
      builder: (context, state) {
        final program = state.selectedProgram;
        final queueItem = state.queueItemForProgram(widget.programId);

        return Scaffold(
          backgroundColor: colors.background,
          appBar: const AppPageBar(title: 'Detail Bantuan Sosial'),
          bottomNavigationBar: program != null
              ? _buildStickyFooter(context, program, queueItem)
              : null,
          body: SafeArea(
            child: _buildBody(context, state, program, queueItem),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    BansosState state,
    BansosProgramEntity? program,
    OfflineQueueItem? queueItem,
  ) {
    final colors = context.appColors;
    if (state.detailStatus == BansosLoadStatus.loading && program == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.detailStatus == BansosLoadStatus.failure && program == null) {
      return ErrorStateView(
        message: state.errorMessage ?? 'Gagal memuat detail program bansos.',
        onRetry: () => context.read<BansosBloc>().add(
          FetchBansosProgramDetailEvent(
            userId: _userId,
            programId: widget.programId,
          ),
        ),
      );
    }
    if (program == null) {
      return const SizedBox.shrink();
    }

    final fmt = DateFormat('dd MMM yyyy');
    final periodText = program.startDate != null && program.endDate != null
        ? '${fmt.format(program.startDate!)} - ${fmt.format(program.endDate!)}'
        : '-';

    return RefreshIndicator(
      color: colors.primary,
      onRefresh: () async {
        context.read<BansosBloc>().add(
          FetchBansosProgramDetailEvent(
            userId: _userId,
            programId: widget.programId,
          ),
        );
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          program.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleLarge.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: program.isActive
                              ? colors.successLight
                              : colors.surfaceElevated,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          program.status.label,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: program.isActive
                                ? colors.success
                                : colors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Jenis: ${program.category} · Periode: $periodText',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Wilayah: ${program.region.isNotEmpty ? program.region : program.organizer}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  if (program.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      program.description,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (queueItem != null)
              _buildLocalQueueCard(context, queueItem)
            else if (program.myReport != null)
              _buildServerReportCard(context, program.myReport!)
            else
              _buildNotReportedCard(context, program),
          ],
        ),
      ),
    );
  }

  Widget _buildNotReportedCard(
    BuildContext context,
    BansosProgramEntity program,
  ) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Laporan Penerimaan Saya',
            style: AppTextStyles.titleMedium.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            program.isActive
                ? 'Anda belum melaporkan penerimaan bantuan sosial untuk program ini.'
                : 'Program bantuan sosial ini sudah ditutup.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocalQueueCard(BuildContext context, OfflineQueueItem item) {
    final colors = context.appColors;
    final payload = item.payload;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Laporan Penerimaan Saya',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.infoLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Menunggu Sinkron',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: colors.info,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.warningLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.warningBorder),
            ),
            child: Text(
              item.status == OfflineItemStatus.failedPermanent
                  ? (item.lastError ?? 'Sinkronisasi ditolak oleh server.')
                  : 'Laporan tersimpan di perangkat dan akan dikirim otomatis saat koneksi tersedia.',
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.warningDark,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _kvRow(
            context,
            'Pemberi',
            payload['giver_name'] as String? ?? '-',
          ),
          const SizedBox(height: 8),
          _kvRow(
            context,
            'Tanggal Terima',
            payload['received_date'] as String? ?? '-',
          ),
        ],
      ),
    );
  }

  Widget _buildServerReportCard(
    BuildContext context,
    BansosReceiptEntity report,
  ) {
    final colors = context.appColors;
    final dateFmt = DateFormat('dd MMMM yyyy');
    final isRejected = report.status == BansosReceiptStatus.rejected;
    final isPending = report.status == BansosReceiptStatus.pending;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Laporan Penerimaan Saya',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isRejected
                      ? colors.errorLight
                      : isPending
                      ? colors.warningLight
                      : colors.successLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  report.status.label,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: isRejected
                        ? colors.error
                        : isPending
                        ? colors.warningDark
                        : colors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (isRejected &&
              (report.rejectionReason ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.errorLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.errorBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alasan Penolakan',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: colors.errorDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    report.rejectionReason!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.errorDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (isPending) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.warningLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.warningBorder),
              ),
              child: Text(
                'Laporan menunggu verifikasi admin. Anda masih dapat mengubah atau menghapus selama program aktif.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.warningDark,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          _kvRow(
            context,
            'Pemberi (${report.giverTier.shortLabel})',
            report.giverCode != null && report.giverCode!.isNotEmpty
                ? '${report.giverName} · ${report.giverCode}'
                : report.giverName,
          ),
          const SizedBox(height: 8),
          _kvRow(
            context,
            'Tanggal Terima',
            dateFmt.format(report.receivedDate),
          ),
          if ((report.notes ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            _kvRow(context, 'Catatan', report.notes!),
          ],
          if (report.attachments.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              'Bukti Penerimaan (${report.attachments.length} file)',
              style: AppTextStyles.labelMedium.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: report.attachments.map((att) {
                final url = _resolveUrl(att.fileUrl);
                return InkWell(
                  onTap: () {
                    if (url.isEmpty) return;
                    if (att.isVideo) {
                      FullscreenVideoViewer.show(
                        context,
                        pathOrUrl: url,
                        httpHeaders: _authHeaders(url),
                      );
                    } else {
                      FullscreenImageViewer.show(
                        context,
                        imagePathOrUrl: url,
                        httpHeaders: _authHeaders(url),
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: att.isVideo
                          ? colors.secondary
                          : colors.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    alignment: Alignment.center,
                    child: att.isVideo
                        ? Text(
                            'Video',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          )
                        : url.isNotEmpty
                        ? AppNetworkImage(
                            imageUrl: url,
                            width: 72,
                            height: 72,
                            fit: BoxFit.cover,
                            httpHeaders: _authHeaders(url),
                          )
                        : Text(
                            'Foto',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _kvRow(BuildContext context, String label, String value) {
    final colors = context.appColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall.copyWith(color: colors.textMuted),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget? _buildStickyFooter(
    BuildContext context,
    BansosProgramEntity program,
    OfflineQueueItem? queueItem,
  ) {
    final colors = context.appColors;

    if (queueItem != null) {
      return _stickyBarWrapper(
        context,
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _confirmCancelLocalQueue(queueItem),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: colors.error,
                  side: BorderSide(color: colors.errorBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Batalkan Antrean',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => context.read<BansosBloc>().add(
                  SyncPendingBansosEvent(userId: _userId),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Kirim Sekarang',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final report = program.myReport;
    final status = program.effectiveStatus;

    if (status == BansosReceiptStatus.notReported && program.isActive) {
      return _stickyBarWrapper(
        context,
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () => _openReportForm(program),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Lapor Terima Bansos',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      );
    }

    if (status == BansosReceiptStatus.rejected &&
        program.isActive &&
        report != null) {
      return _stickyBarWrapper(
        context,
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () => _openReportForm(
              program,
              existingReceipt: report,
              isResubmit: true,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Kirim Ulang Laporan',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      );
    }

    final canMutate =
        report != null &&
        BansosFormValidators.canModifyReceipt(
          programStatus: program.status,
          receiptStatus: status,
        ) &&
        ReportMutationPolicy.canModifyStatus(report.status.apiCode);

    if (canMutate) {
      return _stickyBarWrapper(
        context,
        Row(
          children: [
            SizedBox(
              width: 112,
              height: 48,
              child: OutlinedButton(
                onPressed: () => _confirmDeleteServerReport(report),
                style: OutlinedButton.styleFrom(
                  backgroundColor: colors.errorLight,
                  foregroundColor: colors.error,
                  side: BorderSide(color: colors.errorBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Hapus',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () => _openReportForm(
                    program,
                    existingReceipt: report,
                    isResubmit: false,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Ubah Laporan',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return null;
  }

  Widget _stickyBarWrapper(BuildContext context, Widget child) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}
