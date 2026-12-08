import 'dart:io';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/network/dio_client.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/fullscreen_image_viewer.dart';
import 'package:akar/core/widgets/fullscreen_video_viewer.dart';
import 'package:akar/features/linmas/activation/domain/entities/activation_activity.dart';
import 'package:akar/features/linmas/activation/domain/entities/activation_submission_entity.dart';
import 'package:akar/features/linmas/activation/presentation/bloc/activation_bloc/activation_bloc.dart';
import 'package:akar/features/linmas/activation/presentation/pages/camera_capture_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AddReportBottomSheet extends StatefulWidget {
  final ActivationActivity activity;
  final String? initialAttachmentPath;
  final ActivationSubmissionEntity? initialSubmission;

  const AddReportBottomSheet({
    super.key,
    required this.activity,
    this.initialAttachmentPath,
    this.initialSubmission,
  });

  static void show(
    BuildContext context, {
    required ActivationActivity activity,
    String? initialAttachmentPath,
    ActivationSubmissionEntity? initialSubmission,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddReportBottomSheet(
        activity: activity,
        initialAttachmentPath: initialAttachmentPath,
        initialSubmission: initialSubmission,
      ),
    );
  }

  @override
  State<AddReportBottomSheet> createState() => _AddReportBottomSheetState();
}

class _AddReportBottomSheetState extends State<AddReportBottomSheet> {
  static const int _maxAttachments = 5;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _nikController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  late final List<ActivationAttachmentEntity> _existingAttachments;
  late List<String> _attachments;
  bool _isSubmitting = false;

  bool get _isEditMode => widget.initialSubmission != null;

  int get _totalAttachmentCount =>
      _existingAttachments.length + _attachments.length;

  bool get _hasVideo =>
      _attachments.any(FileSecurityUtils.isVideoPath) ||
      _existingAttachments.any(_isExistingVideo);

  @override
  void initState() {
    super.initState();
    final submission = widget.initialSubmission;
    _existingAttachments = submission?.attachments ?? const [];
    final initialPath = widget.initialAttachmentPath;
    _attachments = (initialPath != null && initialPath.isNotEmpty)
        ? [initialPath]
        : <String>[];

    if (submission != null) {
      _nameController.text = submission.receiverName ?? '';
      _nikController.text = submission.receiverNik ?? '';
      _notesController.text = submission.notes ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nikController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  bool _isExistingVideo(ActivationAttachmentEntity attachment) {
    final mime = (attachment.mimeType ?? '').toLowerCase();
    if (mime.startsWith('video')) return true;
    final path = attachment.fileUrl ?? attachment.filePath ?? '';
    return path.isNotEmpty && FileSecurityUtils.isVideoPath(path);
  }

  String _resolveAttachmentPath(ActivationAttachmentEntity attachment) {
    final raw = (attachment.fileUrl != null && attachment.fileUrl!.isNotEmpty)
        ? attachment.fileUrl!
        : (attachment.filePath ?? '');
    if (raw.startsWith('/')) {
      final baseUri = Uri.tryParse(ApiConstants.baseUrl);
      if (baseUri != null) {
        return baseUri.resolve(raw).toString();
      }
    }
    return raw;
  }

  Map<String, String>? _apiAuthHeaders(String url) {
    final uri = Uri.tryParse(url);
    final base = Uri.tryParse(ApiConstants.baseUrl);
    if (uri == null || base == null || uri.host != base.host) return null;
    final auth = DioClient.instance.options.headers['Authorization'];
    return auth is String && auth.isNotEmpty ? {'Authorization': auth} : null;
  }

  Future<void> _addPhoto() async {
    if (_totalAttachmentCount >= _maxAttachments) {
      _showMessage('Maksimal $_maxAttachments lampiran per laporan.');
      return;
    }

    final newPhoto = await CameraCaptureScreen.open(context);
    if (newPhoto != null && mounted) {
      setState(() {
        _attachments.add(newPhoto);
      });
    }
  }

  Future<void> _addVideo() async {
    if (_totalAttachmentCount >= _maxAttachments) {
      _showMessage('Maksimal $_maxAttachments lampiran per laporan.');
      return;
    }
    if (_hasVideo) {
      _showMessage('Maksimal 1 video per laporan.');
      return;
    }

    final newVideo = await CameraCaptureScreen.openVideo(context);
    if (newVideo != null && mounted) {
      setState(() {
        _attachments.add(newVideo);
      });
    }
  }

  void _removeAttachment(int index) {
    if (!_isEditMode && _attachments.length <= 1) {
      _showMessage('Laporan wajib menyertakan minimal 1 lampiran.');
      return;
    }

    setState(() {
      _attachments.removeAt(index);
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _submitReport() {
    if (!_formKey.currentState!.validate()) return;
    if (!_isEditMode && _attachments.isEmpty) return;

    final isDoorToDoor =
        widget.activity.category == ActivationCategory.doorToDoor;

    if (_isEditMode) {
      final participantId = int.tryParse(widget.activity.id);
      final submissionId = widget.initialSubmission!.id;
      if (participantId == null || participantId <= 0 || submissionId <= 0) {
        _showMessage('ID penugasan tidak valid.');
        return;
      }

      setState(() => _isSubmitting = true);
      context.read<ActivationBloc>().add(
        UpdateActivationSubmissionApiEvent(
          participantId: participantId,
          submissionId: submissionId,
          attachments: _attachments.map(File.new).toList(),
          notes: _notesController.text.trim(),
          receiverNik: isDoorToDoor ? _nikController.text.trim() : null,
          receiverName: isDoorToDoor ? _nameController.text.trim() : null,
          onSuccess: () {
            if (!mounted) return;
            final colors = context.appColors;
            setState(() => _isSubmitting = false);
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Laporan berhasil diperbarui!',
                  style: TextStyle(color: colors.onPrimary),
                ),
                backgroundColor: colors.primary,
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          onError: (message) {
            if (!mounted) return;
            final colors = context.appColors;
            setState(() => _isSubmitting = false);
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
      return;
    }

    setState(() => _isSubmitting = true);

    context.read<ActivationBloc>().add(
      SubmitActivationReportApiEvent(
        participantId: widget.activity.id,
        activityTitle: widget.activity.title,
        attachments: _attachments.map(File.new).toList(),
        notes: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
        receiverNik: isDoorToDoor ? _nikController.text.trim() : null,
        receiverName: isDoorToDoor ? _nameController.text.trim() : null,
        onSuccess: () {
          if (mounted) {
            final colors = context.appColors;
            setState(() => _isSubmitting = false);
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Penyerahan laporan berhasil disimpan!',
                  style: TextStyle(color: colors.onPrimary),
                ),
                backgroundColor: colors.primary,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        onQueued: () {
          if (mounted) {
            final colors = context.appColors;
            setState(() => _isSubmitting = false);
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Tidak ada koneksi. Laporan disimpan dan akan dikirim '
                  'otomatis saat internet tersedia.',
                  style: TextStyle(
                    color: colors.isDark
                        ? colors.onSecondary
                        : colors.textPrimary,
                  ),
                ),
                backgroundColor: colors.warning,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        onError: (message) {
          if (mounted) {
            final colors = context.appColors;
            setState(() => _isSubmitting = false);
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
          }
        },
      ),
    );
  }

  Widget _buildExistingAttachmentTile(
    ActivationAttachmentEntity attachment,
    int index,
  ) {
    final resolved = _resolveAttachmentPath(attachment);
    return _buildAttachmentTile(
      resolved,
      index,
      isVideoOverride: _isExistingVideo(attachment),
      removable: false,
      httpHeaders: _apiAuthHeaders(resolved),
    );
  }

  Widget _buildAttachmentTile(
    String pathOrUrl,
    int index, {
    bool? isVideoOverride,
    bool? removable,
    Map<String, String>? httpHeaders,
  }) {
    final colors = context.appColors;
    const videoOverlayBg = Color(0xFF1E293B); // media-overlay
    const videoOverlayFg = Color(0xFFFFFFFF); // media-overlay
    final isVideo = isVideoOverride ?? FileSecurityUtils.isVideoPath(pathOrUrl);
    final canRemove = removable ?? (_isEditMode || _attachments.length > 1);

    Widget preview;
    if (isVideo) {
      preview = Container(
        width: 100,
        height: 100,
        color: videoOverlayBg,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AkarSvgIcon(
              AkarIconName.play,
              style: AkarIconStyle.bold,
              color: videoOverlayFg,
              cutoutColor: videoOverlayBg,
              size: 36,
            ),
            SizedBox(height: 4),
            Text(
              'Video',
              style: TextStyle(color: videoOverlayFg, fontSize: 11),
            ),
          ],
        ),
      );
    } else if (pathOrUrl.startsWith('http://') ||
        pathOrUrl.startsWith('https://')) {
      preview = AppNetworkImage(
        imageUrl: pathOrUrl,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        httpHeaders: httpHeaders,
        errorIcon: AkarIconName.brokenImage,
        backgroundColor: colors.border,
      );
    } else {
      preview = AppLocalImage(
        path: pathOrUrl,
        width: 100,
        height: 100,
        cacheWidth: 300,
        cacheHeight: 300,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          width: 100,
          height: 100,
          alignment: Alignment.center,
          color: colors.border,
          child: AkarSvgIcon(
            AkarIconName.brokenImage,
            color: colors.textMuted,
            size: 24,
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (isVideo)
            GestureDetector(
              onTap: () => FullscreenVideoViewer.show(
                context,
                pathOrUrl: pathOrUrl,
                title: 'Video Bukti',
                httpHeaders: httpHeaders,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: preview,
              ),
            )
          else
            GestureDetector(
              onTap: () {
                FullscreenImageViewer.show(
                  context,
                  imagePathOrUrl: pathOrUrl,
                  title: 'Foto Bukti ${index + 1}',
                  httpHeaders: httpHeaders,
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: preview,
              ),
            ),
          if (canRemove)
            Positioned(
              top: -6,
              right: -6,
              child: GestureDetector(
                onTap: () => _removeAttachment(index),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: colors.errorSolid,
                    shape: BoxShape.circle,
                  ),
                  child: AkarSvgIcon(
                    AkarIconName.close,
                    size: 14,
                    color: colors.onErrorSolid,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAddTile({
    required AkarIconName icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final colors = context.appColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        height: 100,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: colors.primary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colors.primary.withValues(alpha: 0.3),
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AkarSvgIcon(icon, color: colors.primary, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDoorToDoor =
        widget.activity.category == ActivationCategory.doorToDoor;

    final existingCount = _existingAttachments.length;
    final totalCount = _totalAttachmentCount;
    final addTileCount = totalCount < _maxAttachments
        ? (_hasVideo ? 1 : 2)
        : 0;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: colors.borderStrong,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _isEditMode
                            ? 'Edit Laporan Penyerahan'
                            : 'Laporan Bukti Penyerahan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: AkarSvgIcon(
                        AkarIconName.close,
                        color: colors.textPrimary,
                        size: 22,
                      ),
                    ),
                  ],
                ),
                Divider(height: 16, color: colors.divider),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Foto / Video Bukti Kegiatan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: totalCount >= _maxAttachments
                            ? colors.warning.withValues(alpha: 0.15)
                            : colors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$totalCount/$_maxAttachments Lampiran',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: totalCount >= _maxAttachments
                              ? colors.warning
                              : colors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 108,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: totalCount + addTileCount,
                    itemBuilder: (context, idx) {
                      if (idx < existingCount) {
                        return _buildExistingAttachmentTile(
                          _existingAttachments[idx],
                          idx,
                        );
                      }
                      final localIdx = idx - existingCount;
                      if (localIdx < _attachments.length) {
                        return _buildAttachmentTile(
                          _attachments[localIdx],
                          localIdx,
                        );
                      }
                      if (idx == totalCount) {
                        return _buildAddTile(
                          icon: AkarIconName.camera,
                          label: '+ Foto',
                          onTap: _addPhoto,
                        );
                      }
                      return _buildAddTile(
                        icon: AkarIconName.video,
                        label: '+ Video',
                        onTap: _addVideo,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                if (isDoorToDoor) ...[
                  _buildMandatoryLabel('Nama Penerima'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    onTapOutside: (event) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    style: TextStyle(color: colors.textPrimary),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Nama penerima wajib diisi';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: 'Masukkan nama penerima...',
                      hintStyle: TextStyle(color: colors.textMuted),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(14),
                        child: AkarSvgIcon(
                          AkarIconName.person,
                          color: colors.primary,
                          size: 20,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _buildMandatoryLabel('NIK Penerima'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nikController,
                    onTapOutside: (event) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: colors.textPrimary),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'NIK penerima wajib diisi';
                      }
                      if (val.trim().length < 16) {
                        return 'NIK harus terdiri dari 16 digit';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      hintText: 'Masukkan 16 digit NIK...',
                      hintStyle: TextStyle(color: colors.textMuted),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(14),
                        child: AkarSvgIcon(
                          AkarIconName.idCard,
                          color: colors.primary,
                          size: 20,
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                Text(
                  'Catatan',
                  style: AppTextStyles.labelMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _notesController,
                  onTapOutside: (event) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  maxLines: 2,
                  style: TextStyle(color: colors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Tambahkan catatan laporan (opsional)...',
                    hintStyle: TextStyle(color: colors.textMuted),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(14),
                      child: AkarSvgIcon(
                        AkarIconName.edit,
                        color: colors.primary,
                        size: 20,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SafeArea(
                  top: false,
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _submitReport,
                      icon: _isSubmitting
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: colors.onPrimary,
                                strokeWidth: 2,
                              ),
                            )
                          : null,
                      label: Text(
                        _isSubmitting
                            ? (_isEditMode ? 'Menyimpan...' : 'Mengirim...')
                            : (_isEditMode ? 'Simpan Perubahan' : 'Kirim'),
                        style: AppTextStyles.titleMedium.copyWith(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMandatoryLabel(String label) {
    final colors = context.appColors;
    return RichText(
      text: TextSpan(
        text: label,
        style: AppTextStyles.labelMedium.copyWith(
          fontWeight: FontWeight.bold,
          color: colors.textPrimary,
        ),
        children: [
          TextSpan(
            text: ' *',
            style: TextStyle(color: colors.error, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
