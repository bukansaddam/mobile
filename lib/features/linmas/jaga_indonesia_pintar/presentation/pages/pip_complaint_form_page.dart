import 'dart:io';

import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/web_demo/media/demo_media_picker_sheet.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/fullscreen_image_viewer.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_complaint_bloc/pip_complaint_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_form_section_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

typedef PipComplaintPhotoPickerCallback =
    Future<String?> Function(BuildContext context, ImageSource source);

/// Form Buat Pengaduan PIP (Screen 18):
/// layout flat tanpa outer card seperti Laporan Insidentil & Bank Sampah,
/// dropdown Kategori Kendala, strip otomatis siswa aktif (kondisional), dan sticky CTA.
class PipComplaintFormPage extends StatefulWidget {
  final PipStudentProfile? activeStudent;
  final String academicYear;
  final String? defaultPhone;
  final PipComplaintCategory initialCategory;
  final PipComplaintPhotoPickerCallback? pickPhotoOverride;

  const PipComplaintFormPage({
    super.key,
    this.activeStudent,
    this.academicYear = '2025/2026',
    this.defaultPhone,
    this.initialCategory = PipComplaintCategory.danaBelumCair,
    this.pickPhotoOverride,
  });

  @override
  State<PipComplaintFormPage> createState() => _PipComplaintFormPageState();
}

class _PipComplaintFormPageState extends State<PipComplaintFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  late final TextEditingController _phoneController;

  late PipComplaintCategory _selectedCategory;
  String? _attachmentPath;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    String phone = widget.defaultPhone ?? widget.activeStudent?.parentPhone ?? '';
    if (phone.isEmpty) {
      try {
        final authState = context.read<AuthBloc>().state;
        if (authState is AuthAuthenticated) {
          phone = authState.user.phoneNumber?.trim() ?? '';
        }
      } catch (_) {}
    }
    _phoneController = TextEditingController(text: phone);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String? get _studentSummary {
    final s = widget.activeStudent;
    if (s == null) return null;
    return '${s.studentName} · NISN ${s.nisn} (${s.schoolName})';
  }

  Future<void> _pickPhoto() async {
    if (WebDemoConfig.isEnabled && widget.pickPhotoOverride == null) {
      final path = await DemoMediaPickerSheet.show(
        context,
        kind: WebDemoMediaKind.complaint,
      );
      if (!mounted || path == null || path.trim().isEmpty) return;
      setState(() => _attachmentPath = path);
      return;
    }
    final colors = context.appColors;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.borderStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Pilih Sumber Foto Bukti',
                style: AppTextStyles.titleMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              ListTile(
                leading: AkarSvgIcon(
                  AkarIconName.camera,
                  style: AkarIconStyle.bulk,
                  size: 22,
                  color: colors.primaryDark,
                ),
                title: const Text('Kamera'),
                onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
              ),
              ListTile(
                leading: AkarSvgIcon(
                  AkarIconName.gallery,
                  style: AkarIconStyle.bulk,
                  size: 22,
                  color: colors.primaryDark,
                ),
                title: const Text('Galeri'),
                onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null || !mounted) return;

    String? path;
    if (widget.pickPhotoOverride != null) {
      path = await widget.pickPhotoOverride!(context, source);
    } else {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );
      path = picked?.path;
    }

    if (!mounted || path == null || path.trim().isEmpty) return;
    setState(() => _attachmentPath = path);
  }

  void _submit() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.read<PipComplaintBloc>().add(
      CreatePipComplaintEvent(
        category: _selectedCategory,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        attachmentPath: _attachmentPath,
        studentSummary: _studentSummary,
      ),
    );
  }

  InputDecoration _flatInputDecoration({
    required AppColorScheme colors,
    required String hintText,
    AkarIconName? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: AppTextStyles.bodyMedium.copyWith(color: colors.textSecondary),
      counterText: '',
      prefixIcon: prefixIcon != null
          ? Padding(
              padding: const EdgeInsets.all(14),
              child: AkarSvgIcon(
                prefixIcon,
                style: AkarIconStyle.outline,
                size: 20,
                color: colors.primaryDark,
              ),
            )
          : null,
      filled: true,
      fillColor: colors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.borderStrong),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.borderStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.primaryDark, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.error, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final student = widget.activeStudent;

    return BlocConsumer<PipComplaintBloc, PipComplaintState>(
      listenWhen: (prev, curr) {
        if (curr is! PipComplaintLoaded) return false;
        final prevTicket = prev is PipComplaintLoaded ? prev.createdTicket : null;
        final prevErr = prev is PipComplaintLoaded ? prev.errorMessage : null;
        return (curr.createdTicket != null && curr.createdTicket != prevTicket) ||
            (curr.errorMessage != null && curr.errorMessage != prevErr);
      },
      listener: (context, state) {
        if (state is PipComplaintLoaded) {
          if (state.errorMessage != null) {
            AppToast.showError(context, message: state.errorMessage!);
          } else if (state.createdTicket != null) {
            AppToast.showSuccess(
              context,
              message:
                  'Pengaduan ${state.createdTicket!.ticketCode} berhasil dikirim.',
            );
            Navigator.of(context).pop(state.createdTicket);
          }
        }
      },
      builder: (context, state) {
        final isSubmitting =
            state is PipComplaintLoaded && state.isSubmitting;

        return Scaffold(
          backgroundColor: colors.background,
          appBar: const AppPageBar(title: 'Buat Pengaduan PIP'),
          body: Form(
            key: _formKey,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (student != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primaryLight,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.primaryBorder),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: colors.primaryBorder),
                            ),
                            child: AkarSvgIcon(
                              AkarIconName.dataSiswa,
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
                                  'Data Terlampir Otomatis',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: colors.primaryDark,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${student.studentName} · NISN ${student.nisn}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${student.schoolName} · Periode ${widget.academicYear}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: colors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  const PipFieldLabel(label: 'Kategori Kendala'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<PipComplaintCategory>(
                    key: const ValueKey('pip_complaint_category_dropdown'),
                    initialValue: _selectedCategory,
                    isExpanded: true,
                    icon: AkarSvgIcon(
                      AkarIconName.chevronDown,
                      style: AkarIconStyle.outline,
                      size: 20,
                      color: colors.primaryDark,
                    ),
                    decoration: _flatInputDecoration(
                      colors: colors,
                      hintText: 'Pilih kategori kendala',
                    ),
                    items: PipComplaintCategory.values
                        .map(
                          (cat) => DropdownMenuItem<PipComplaintCategory>(
                            value: cat,
                            child: Text(
                              cat.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategory = val);
                    },
                  ),
                  const SizedBox(height: 14),
                  const PipFieldLabel(label: 'Judul Singkat'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    onTapOutside: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    decoration: _flatInputDecoration(
                      colors: colors,
                      hintText: 'Contoh: Dana PIP Semester 1 belum masuk rekening',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Judul singkat wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  const PipFieldLabel(label: 'Deskripsi Kendala'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    onTapOutside: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    decoration: _flatInputDecoration(
                      colors: colors,
                      hintText:
                          'Jelaskan kendala atau kronologi secara jelas agar mudah diverifikasi',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Deskripsi kendala wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Lampiran Foto',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleMedium.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_attachmentPath == null ? 0 : 1}/1 lampiran',
                        style: AppTextStyles.labelSmall.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _attachmentPath != null
                              ? colors.warning
                              : colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Opsional. Lampirkan foto buku tabungan, tangkapan layar, atau dokumen pendukung.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textMuted,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildPhotoAttachmentArea(context, colors),
                  const SizedBox(height: 14),
                  const PipFieldLabel(label: 'No. HP / WhatsApp Aktif'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(15),
                    ],
                    onTapOutside: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    decoration: _flatInputDecoration(
                      colors: colors,
                      hintText: 'Nomor HP / WhatsApp yang bisa dihubungi',
                      prefixIcon: AkarIconName.phone,
                    ),
                    validator: (v) {
                      final s = v?.trim() ?? '';
                      if (s.isEmpty) return 'Nomor HP / WhatsApp wajib diisi';
                      if (s.length < 9) return 'Nomor HP minimal 9 digit';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
            decoration: BoxDecoration(
              color: colors.surface,
              boxShadow: [
                BoxShadow(
                  color: colors.shadow.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: AppTextStyles.button,
                  ),
                  child: isSubmitting
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: colors.onPrimary,
                          ),
                        )
                      : const Text('Kirim Pengaduan'),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhotoAttachmentArea(
    BuildContext context,
    AppColorScheme colors,
  ) {
    final path = _attachmentPath?.trim();
    if (path == null || path.isEmpty) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Material(
          color: colors.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: _pickPhoto,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.borderStrong, width: 1.5),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AkarSvgIcon(
                    AkarIconName.camera,
                    style: AkarIconStyle.bold,
                    size: 26,
                    color: colors.textMuted,
                    cutoutColor: colors.surfaceElevated,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Foto',
                    style: AppTextStyles.labelSmall.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final file = File(path);
    final fileName = path.split(RegExp(r'[/\\]')).last;

    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              onTap: () => FullscreenImageViewer.show(
                context,
                imagePathOrUrl: path,
                title: fileName,
              ),
              child: Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: AppLocalImage.canDisplay(file.path)
                      ? AppLocalImage(
                          path: file.path,
                          fit: BoxFit.cover,
                          cacheWidth: 300,
                          cacheHeight: 300,
                          errorBuilder: (_, _, _) => Center(
                            child: Icon(
                              Icons.broken_image_rounded,
                              color: colors.textMuted,
                            ),
                          ),
                        )
                      : Center(
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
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
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.labelSmall.copyWith(
                                      fontSize: 9.5,
                                      color: colors.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
              ),
            ),
            Positioned(
              top: -8,
              right: -8,
              child: Tooltip(
                message: 'Hapus lampiran',
                child: InkWell(
                  onTap: () => setState(() => _attachmentPath = null),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.errorSolid,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      color: colors.onErrorSolid,
                      size: 14,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
