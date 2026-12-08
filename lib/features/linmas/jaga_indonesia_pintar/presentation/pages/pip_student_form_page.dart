import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/web_demo/media/demo_media_picker_sheet.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_dialogs.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_assistance_bloc/pip_assistance_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_form_review_step.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_form_section_card.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_form_step_indicator.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

typedef PipDocumentPickerCallback =
    Future<String?> Function(
      BuildContext context,
      PipDocumentType documentType,
      ImageSource source,
    );

/// Formulir 3 Langkah pengajuan/pembaruan data anak PIP:
/// 1. Data Siswa (`PipFormSectionCard` gaya Jaga Tanah + Dropdown Jenjang Pendidikan)
/// 2. Dokumen Wajib (flat tanpa outer card, dinamis mengikuti `requiredDocuments`)
/// 3. Review Data (`PipFormReviewStep` + `AppDialogs.showConfirmation` sebelum kirim)
class PipStudentFormPage extends StatefulWidget {
  final PipStudentProfile? initialProfile;
  final String? defaultParentName;
  final String? defaultParentPhone;
  final List<PipDocumentType> requiredDocuments;
  final PipDocumentPickerCallback? pickDocumentOverride;
  final Future<void> Function(PipStudentProfile profile, bool isEdit)? onSubmit;

  const PipStudentFormPage({
    super.key,
    this.initialProfile,
    this.defaultParentName,
    this.defaultParentPhone,
    this.requiredDocuments = PipDocumentType.values,
    this.pickDocumentOverride,
    this.onSubmit,
  });

  @override
  State<PipStudentFormPage> createState() => _PipStudentFormPageState();
}

class _PipStudentFormPageState extends State<PipStudentFormPage> {
  final _step1FormKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  late final TextEditingController _studentNameController;
  late final TextEditingController _nisnController;
  late final TextEditingController _nikController;
  late final TextEditingController _schoolNameController;
  late final TextEditingController _parentNameController;
  late final TextEditingController _parentPhoneController;

  late String _educationLevel;
  late String _gradeClass;
  late Map<PipDocumentType, String> _documents;
  late Map<PipDocumentType, String> _documentFileNames;

  int _currentStep = 0;
  bool _showDocumentErrors = false;
  bool _isSubmitting = false;
  PipStudentProfile? _pendingProfile;
  Map<String, String> _serverFieldErrors = const {};

  static const Set<String> _step0Fields = {
    'student_name',
    'nisn',
    'nik',
    'school_name',
    'education_level',
    'grade_class',
    'parent_name',
    'parent_phone',
  };

  bool get _isEditing => widget.initialProfile != null;

  int get _uploadedCount => widget.requiredDocuments
      .where((doc) => (_documents[doc]?.trim().isNotEmpty ?? false))
      .length;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialProfile;
    _studentNameController = TextEditingController(
      text: initial?.studentName ?? '',
    );
    _nisnController = TextEditingController(text: initial?.nisn ?? '');
    _nikController = TextEditingController(text: initial?.nik ?? '');
    _schoolNameController = TextEditingController(
      text: initial?.schoolName ?? '',
    );

    String defaultParentName =
        initial?.parentName ?? widget.defaultParentName ?? '';
    String defaultParentPhone =
        initial?.parentPhone ?? widget.defaultParentPhone ?? '';
    if (defaultParentName.isEmpty || defaultParentPhone.isEmpty) {
      try {
        final authState = context.read<AuthBloc>().state;
        if (authState is AuthAuthenticated) {
          if (defaultParentName.isEmpty) {
            defaultParentName = authState.user.name?.trim() ?? '';
          }
          if (defaultParentPhone.isEmpty) {
            defaultParentPhone = authState.user.phoneNumber?.trim() ?? '';
          }
        }
      } catch (_) {}
    }

    _parentNameController = TextEditingController(text: defaultParentName);
    _parentPhoneController = TextEditingController(text: defaultParentPhone);

    _educationLevel = initial?.educationLevel ?? 'SD';
    final grades = PipEducationLevelOption.gradesForLevel(_educationLevel);
    _gradeClass = (initial != null && grades.contains(initial.gradeClass))
        ? initial.gradeClass
        : grades.first;
    _documents = Map<PipDocumentType, String>.from(initial?.documents ?? {});
    _documentFileNames = Map<PipDocumentType, String>.from(
      initial?.documentFileNames ?? {},
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _studentNameController.dispose();
    _nisnController.dispose();
    _nikController.dispose();
    _schoolNameController.dispose();
    _parentNameController.dispose();
    _parentPhoneController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _onLevelChanged(String level) {
    final grades = PipEducationLevelOption.gradesForLevel(level);
    setState(() {
      _educationLevel = level;
      if (!grades.contains(_gradeClass)) {
        _gradeClass = grades.first;
      }
    });
  }

  void _goToStep(int targetStep) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _currentStep = targetStep);
    _scrollToTop();
  }

  void _goToDocumentsStep() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_step1FormKey.currentState?.validate() ?? false)) return;
    _goToStep(1);
  }

  void _goToReviewStep() {
    FocusManager.instance.primaryFocus?.unfocus();
    final hasAllDocs = _uploadedCount == widget.requiredDocuments.length;
    if (!hasAllDocs) {
      setState(() => _showDocumentErrors = true);
      AppToast.showError(
        context,
        message: 'Lengkapi seluruh dokumen wajib terlebih dahulu.',
      );
      return;
    }
    _goToStep(2);
  }

  PipAssistanceBloc? _maybeAssistanceBloc(BuildContext context) {
    try {
      return context.read<PipAssistanceBloc>();
    } catch (_) {
      return null;
    }
  }

  String? _serverErrorFor(String key) => _serverFieldErrors[key];

  String? _documentServerError(PipDocumentType doc) =>
      _serverFieldErrors['documents.${doc.apiKey}'] ??
      _serverFieldErrors['documents[${doc.apiKey}]'] ??
      _serverFieldErrors[doc.apiKey];

  void _clearServerError(String key) {
    if (_serverFieldErrors.containsKey(key)) {
      setState(() {
        final next = Map<String, String>.from(_serverFieldErrors)..remove(key);
        _serverFieldErrors = next;
      });
    }
  }

  int? _resolveStepForFieldErrors(Map<String, String> errors) {
    if (errors.isEmpty) return null;
    for (final key in errors.keys) {
      if (_step0Fields.contains(key)) return 0;
    }
    for (final key in errors.keys) {
      if (key.startsWith('documents') ||
          PipDocumentType.fromApiKey(key) != null) {
        return 1;
      }
    }
    if (errors.containsKey('declaration_accepted')) return 2;
    return null;
  }

  void _handleServerValidationErrors(Map<String, String> errors) {
    if (errors.isEmpty) return;
    final targetStep = _resolveStepForFieldErrors(errors);
    setState(() {
      _serverFieldErrors = Map<String, String>.from(errors);
      if (targetStep == 1) _showDocumentErrors = true;
      if (targetStep != null) _currentStep = targetStep;
    });
    if (targetStep == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _step1FormKey.currentState?.validate();
      });
    }
    _scrollToTop();
  }

  Future<void> _confirmAndSubmit() async {
    final assistanceBloc = _maybeAssistanceBloc(context);
    final blocSubmitting =
        assistanceBloc?.state is PipAssistanceLoaded &&
        (assistanceBloc!.state as PipAssistanceLoaded).isSubmitting;
    if (_isSubmitting || blocSubmitting) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final colors = context.appColors;
    final totalDocs = widget.requiredDocuments.length;
    final studentName = _studentNameController.text.trim();
    final nisn = _nisnController.text.trim();
    final schoolName = _schoolNameController.text.trim();

    final confirmed = await AppDialogs.showConfirmation(
      context,
      title: _isEditing ? 'Simpan Perubahan Data?' : 'Kirim Data Siswa?',
      message:
          'Pastikan identitas anak, data sekolah, dan dokumen wajib sudah sesuai dokumen asli. Data masih dapat diperbarui sebelum Surat Keputusan (SK) terbit.',
      confirmText: _isEditing ? 'Ya, Simpan' : 'Ya, Kirim',
      cancelText: 'Periksa Lagi',
      icon: AkarIconName.send,
      customContent: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                AkarSvgIcon(
                  AkarIconName.dataSiswa,
                  style: AkarIconStyle.bulk,
                  size: 16,
                  color: colors.primaryDark,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$studentName · NISN $nisn',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                AkarSvgIcon(
                  AkarIconName.cekStatus,
                  style: AkarIconStyle.bold,
                  size: 16,
                  color: colors.success,
                  cutoutColor: colors.onPrimary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$schoolName · $_uploadedCount/$totalDocs Dokumen Lengkap',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (!confirmed || !mounted) return;

    final profile = PipStudentProfile(
      studentName: studentName,
      nisn: nisn,
      nik: _nikController.text.trim(),
      schoolName: schoolName,
      educationLevel: _educationLevel,
      gradeClass: _gradeClass,
      parentName: _parentNameController.text.trim(),
      parentPhone: _parentPhoneController.text.trim(),
      documents: Map<PipDocumentType, String>.unmodifiable(_documents),
      documentFileNames: Map<PipDocumentType, String>.unmodifiable(
        _documentFileNames,
      ),
      submittedAt: DateTime.now(),
    );

    if (widget.onSubmit != null) {
      setState(() => _isSubmitting = true);
      try {
        await widget.onSubmit!(profile, _isEditing);
        if (!mounted) return;
        Navigator.of(context).pop(profile);
      } finally {
        if (mounted) setState(() => _isSubmitting = false);
      }
      return;
    }

    if (assistanceBloc != null) {
      _pendingProfile = profile;
      setState(() => _serverFieldErrors = const {});
      assistanceBloc.add(
        SubmitPipStudentProfileEvent(
          profile: profile,
          isEdit: _isEditing,
          declarationAccepted: true,
        ),
      );
      return;
    }

    if (!mounted) return;
    Navigator.of(context).pop(profile);
  }

  Future<void> _pickDocument(PipDocumentType docType) async {
    String? path;
    if (WebDemoConfig.isEnabled && widget.pickDocumentOverride == null) {
      path = await DemoMediaPickerSheet.show(
        context,
        kind: WebDemoMediaKind.general,
      );
    } else {
      final source = await _showPhotoSourceSheet();
      if (source == null || !mounted) return;

      if (widget.pickDocumentOverride != null) {
        path = await widget.pickDocumentOverride!(context, docType, source);
      } else {
        final picker = ImagePicker();
        final picked = await picker.pickImage(
          source: source,
          imageQuality: 85,
          maxWidth: 1600,
        );
        path = picked?.path;
      }
    }

    if (!mounted || path == null || path.trim().isEmpty) return;
    setState(() {
      _documents[docType] = path!;
      _documentFileNames[docType] = path.trim().split(RegExp(r'[/\\]')).last;
      if (_serverFieldErrors.isNotEmpty) {
        final next = Map<String, String>.from(_serverFieldErrors)
          ..remove('documents.${docType.apiKey}')
          ..remove('documents[${docType.apiKey}]')
          ..remove(docType.apiKey);
        _serverFieldErrors = next;
      }
    });
  }

  Future<ImageSource?> _showPhotoSourceSheet() {
    final colors = context.appColors;
    return showModalBottomSheet<ImageSource>(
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
                'Pilih Sumber Foto',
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
  }

  InputDecoration _jtInputDecoration({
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
    final assistanceBloc = _maybeAssistanceBloc(context);
    if (assistanceBloc == null || widget.onSubmit != null) {
      return _buildScaffold(context, isSubmitting: _isSubmitting);
    }

    return BlocConsumer<PipAssistanceBloc, PipAssistanceState>(
      bloc: assistanceBloc,
      listenWhen: (prev, curr) {
        if (curr is! PipAssistanceLoaded) return false;
        final prevCount = prev is PipAssistanceLoaded ? prev.submissionCount : 0;
        final prevErr = prev is PipAssistanceLoaded ? prev.errorMessage : null;
        return curr.submissionCount > prevCount ||
            (curr.errorMessage != null && curr.errorMessage != prevErr);
      },
      listener: (context, state) {
        if (state is! PipAssistanceLoaded) return;
        if (state.errorMessage != null) {
          AppToast.showError(context, message: state.errorMessage!);
          if (state.fieldErrors.isNotEmpty) {
            _handleServerValidationErrors(state.fieldErrors);
          }
          return;
        }
        Navigator.of(context).pop(_pendingProfile ?? state.record.student);
      },
      builder: (context, state) {
        final submitting =
            _isSubmitting ||
            (state is PipAssistanceLoaded && state.isSubmitting);
        return _buildScaffold(context, isSubmitting: submitting);
      },
    );
  }

  Widget _buildScaffold(BuildContext context, {required bool isSubmitting}) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppPageBar(
        title: _isEditing ? 'Perbarui Data Siswa' : 'Lengkapi Data Anak PIP',
      ),
      body: Column(
        children: [
          PipFormStepIndicator(
            currentStep: _currentStep,
            onStepTap: _goToStep,
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              child: switch (_currentStep) {
                0 => _buildStep1StudentForm(colors),
                1 => _buildStep2DocumentsForm(colors),
                _ => PipFormReviewStep(
                    studentName: _studentNameController.text.trim(),
                    nisn: _nisnController.text.trim(),
                    nik: _nikController.text.trim(),
                    schoolName: _schoolNameController.text.trim(),
                    educationLevel: _educationLevel,
                    gradeClass: _gradeClass,
                    parentName: _parentNameController.text.trim(),
                    parentPhone: _parentPhoneController.text.trim(),
                    requiredDocuments: widget.requiredDocuments,
                    documents: _documents,
                    documentFileNames: _documentFileNames,
                    onEditStep: _goToStep,
                  ),
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildStickyBottomBar(
        colors,
        isSubmitting: isSubmitting,
      ),
    );
  }

  Widget _buildStep1StudentForm(AppColorScheme colors) {
    final grades = PipEducationLevelOption.gradesForLevel(_educationLevel);
    return Form(
      key: _step1FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PipFormSectionCard(
            title: 'Data Siswa',
            icon: AkarIconName.dataSiswa,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PipFieldLabel(label: 'Nama Lengkap Siswa'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _studentNameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  decoration: _jtInputDecoration(
                    colors: colors,
                    hintText: 'Sesuai Kartu Keluarga atau ijazah',
                  ),
                  onChanged: (_) => _clearServerError('student_name'),
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (s.isEmpty) return 'Nama siswa wajib diisi';
                    if (s.length < 3) return 'Nama siswa minimal 3 karakter';
                    return _serverErrorFor('student_name');
                  },
                ),
                const SizedBox(height: 14),
                const PipFieldLabel(label: 'NISN (10 digit)'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nisnController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  decoration: _jtInputDecoration(
                    colors: colors,
                    hintText: 'Masukkan 10 digit nomor NISN',
                  ),
                  onChanged: (_) => _clearServerError('nisn'),
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (s.isEmpty) return 'NISN wajib diisi';
                    if (s.length != 10) return 'NISN harus tepat 10 digit angka';
                    return _serverErrorFor('nisn');
                  },
                ),
                const SizedBox(height: 14),
                const PipFieldLabel(label: 'NIK Siswa (16 digit)'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nikController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                  ],
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  decoration: _jtInputDecoration(
                    colors: colors,
                    hintText: 'Masukkan 16 digit NIK siswa pada KK',
                  ),
                  onChanged: (_) => _clearServerError('nik'),
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (s.isEmpty) return 'NIK siswa wajib diisi';
                    if (s.length != 16) {
                      return 'NIK siswa harus tepat 16 digit angka';
                    }
                    return _serverErrorFor('nik');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PipFormSectionCard(
            title: 'Data Sekolah',
            icon: AkarIconName.jagaIndonesiaPintar,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PipFieldLabel(label: 'Nama Sekolah'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _schoolNameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  decoration: _jtInputDecoration(
                    colors: colors,
                    hintText: 'Masukkan nama lengkap sekolah',
                  ),
                  onChanged: (_) => _clearServerError('school_name'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama sekolah wajib diisi'
                      : _serverErrorFor('school_name'),
                ),
                const SizedBox(height: 14),
                const PipFieldLabel(label: 'Jenjang Pendidikan'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: const ValueKey('pip_education_level_dropdown'),
                  initialValue: _educationLevel,
                  isExpanded: true,
                  icon: AkarSvgIcon(
                    AkarIconName.chevronDown,
                    style: AkarIconStyle.outline,
                    size: 20,
                    color: colors.primaryDark,
                  ),
                  decoration: _jtInputDecoration(
                    colors: colors,
                    hintText: 'Pilih jenjang pendidikan',
                  ),
                  items: PipEducationLevelOption.all
                      .map(
                        (opt) => DropdownMenuItem<String>(
                          value: opt.code,
                          child: Text(
                            opt.displayLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) _onLevelChanged(value);
                  },
                ),
                const SizedBox(height: 4),
                Text(
                  'Pilih jenjang: SD, SMP, SMA, atau SMK',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 14),
                const PipFieldLabel(label: 'Kelas'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: ValueKey('pip_grade_dropdown_$_educationLevel'),
                  initialValue: _gradeClass,
                  isExpanded: true,
                  icon: AkarSvgIcon(
                    AkarIconName.chevronDown,
                    style: AkarIconStyle.outline,
                    size: 20,
                    color: colors.primaryDark,
                  ),
                  decoration: _jtInputDecoration(
                    colors: colors,
                    hintText: 'Pilih kelas',
                  ),
                  items: grades
                      .map(
                        (g) => DropdownMenuItem<String>(
                          value: g,
                          child: Text(
                            'Kelas $g',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _gradeClass = value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PipFormSectionCard(
            title: 'Data Orang Tua / Wali',
            icon: AkarIconName.groups,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PipFieldLabel(label: 'Nama Orang Tua / Wali'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _parentNameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  decoration: _jtInputDecoration(
                    colors: colors,
                    hintText: 'Nama petugas atau wali siswa',
                  ),
                  onChanged: (_) => _clearServerError('parent_name'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama orang tua / wali wajib diisi'
                      : _serverErrorFor('parent_name'),
                ),
                const SizedBox(height: 14),
                const PipFieldLabel(label: 'Nomor HP Aktif'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _parentPhoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(15),
                  ],
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  decoration: _jtInputDecoration(
                    colors: colors,
                    hintText: 'Nomor telepon / WhatsApp aktif',
                    prefixIcon: AkarIconName.phone,
                  ),
                  onChanged: (_) => _clearServerError('parent_phone'),
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (s.isEmpty) return 'Nomor HP wajib diisi';
                    if (s.length < 9) return 'Nomor HP minimal 9 digit';
                    return _serverErrorFor('parent_phone');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2DocumentsForm(AppColorScheme colors) {
    final totalDocs = widget.requiredDocuments.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: colors.primaryLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.primaryBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                  AkarIconName.dokumen,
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Unggah Dokumen Wajib',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleMedium.copyWith(
                              color: colors.primaryDark,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        JagaStatusBadge(
                          label: '$_uploadedCount/$totalDocs',
                          foregroundColor: colors.onPrimary,
                          backgroundColor: colors.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Seluruh dokumen wajib dilampirkan agar dapat lanjut ke tahap review.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textPrimary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final doc in widget.requiredDocuments)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _DocumentUploadCard(
              doc: doc,
              filePath: _documents[doc],
              fileNameOverride: _documentFileNames[doc],
              serverError: _documentServerError(doc),
              showError: _showDocumentErrors,
              onAttach: () => _pickDocument(doc),
              onRemove: () => setState(() {
                _documents.remove(doc);
                _documentFileNames.remove(doc);
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildStickyBottomBar(
    AppColorScheme colors, {
    required bool isSubmitting,
  }) {
    final String primaryLabel;
    final VoidCallback? primaryAction;
    if (_currentStep == 0) {
      primaryLabel = 'Lanjut ke Dokumen';
      primaryAction = _goToDocumentsStep;
    } else if (_currentStep == 1) {
      primaryLabel = 'Lanjut ke Review';
      primaryAction = _goToReviewStep;
    } else {
      primaryLabel = _isEditing ? 'Simpan Perubahan' : 'Kirim Data Siswa';
      primaryAction = isSubmitting ? null : _confirmAndSubmit;
    }

    return Container(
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
        child: Row(
          children: [
            if (_currentStep > 0) ...[
              Expanded(
                flex: 2,
                child: OutlinedButton(
                  onPressed: isSubmitting
                      ? null
                      : () => _goToStep(_currentStep - 1),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    foregroundColor: colors.textPrimary,
                    side: BorderSide(color: colors.borderStrong),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: AppTextStyles.button,
                  ),
                  child: const Text('Kembali'),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 3,
              child: ElevatedButton(
                onPressed: primaryAction,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  disabledBackgroundColor: colors.primary.withValues(
                    alpha: 0.45,
                  ),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: AppTextStyles.button,
                ),
                child: isSubmitting
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onPrimary,
                        ),
                      )
                    : Text(
                        primaryLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentUploadCard extends StatelessWidget {
  final PipDocumentType doc;
  final String? filePath;
  final String? fileNameOverride;
  final String? serverError;
  final bool showError;
  final VoidCallback onAttach;
  final VoidCallback onRemove;

  const _DocumentUploadCard({
    required this.doc,
    required this.filePath,
    this.fileNameOverride,
    this.serverError,
    required this.showError,
    required this.onAttach,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasFile = filePath != null && filePath!.trim().isNotEmpty;
    final hasServerError =
        serverError != null && serverError!.trim().isNotEmpty;
    final isError = (!hasFile && showError) || hasServerError;
    final fileName = (fileNameOverride?.trim().isNotEmpty ?? false)
        ? fileNameOverride!.trim()
        : hasFile
        ? filePath!.trim().split(RegExp(r'[/\\]')).last
        : '';

    final Color borderColor;
    final double borderWidth;
    if (isError) {
      borderColor = colors.error;
      borderWidth = 1.4;
    } else if (hasFile) {
      borderColor = colors.primaryBorder;
      borderWidth = 1.2;
    } else {
      borderColor = colors.borderStrong;
      borderWidth = 1.0;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PipFieldLabel(
            label: doc.label,
            isRequired: true,
            trailing: JagaStatusBadge(
              label: hasFile ? 'Terunggah' : 'Wajib',
              foregroundColor: hasFile
                  ? colors.success
                  : isError
                  ? colors.errorDark
                  : colors.warningDark,
              backgroundColor: hasFile
                  ? colors.successLight
                  : isError
                  ? colors.errorLight
                  : colors.warningLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            doc.helperText,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 10),
          if (hasFile) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colors.primaryLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.primaryBorder),
              ),
              child: Row(
                children: [
                  _DocumentPreviewThumb(doc: doc, filePath: filePath!),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelMedium.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Foto terlampir · Siap diverifikasi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.success,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onAttach,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 40),
                      foregroundColor: colors.textPrimary,
                      side: BorderSide(color: colors.borderStrong),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: AkarSvgIcon(
                      AkarIconName.refresh,
                      style: AkarIconStyle.outline,
                      size: 16,
                      color: colors.textPrimary,
                    ),
                    label: const Text(
                      'Ganti Foto',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onRemove,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 40),
                      foregroundColor: colors.error,
                      side: BorderSide(color: colors.errorBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: AkarSvgIcon(
                      AkarIconName.delete,
                      style: AkarIconStyle.outline,
                      size: 16,
                      color: colors.error,
                    ),
                    label: const Text(
                      'Hapus Foto',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            OutlinedButton.icon(
              onPressed: onAttach,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 46),
                backgroundColor: colors.surfaceElevated,
                foregroundColor: colors.primaryDark,
                side: BorderSide(
                  color: isError ? colors.error : colors.borderStrong,
                  width: 1.2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: AkarSvgIcon(
                AkarIconName.camera,
                style: AkarIconStyle.outline,
                size: 18,
                color: colors.primaryDark,
              ),
              label: const Text(
                'Lampirkan Foto',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            if (isError) ...[
              const SizedBox(height: 6),
              Text(
                hasServerError
                    ? serverError!.trim()
                    : '${doc.label} wajib dilampirkan.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
          if (hasFile && hasServerError) ...[
            const SizedBox(height: 6),
            Text(
              serverError!.trim(),
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DocumentPreviewThumb extends StatelessWidget {
  final PipDocumentType doc;
  final String filePath;

  const _DocumentPreviewThumb({required this.doc, required this.filePath});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final trimmed = filePath.trim();
    if (PipStudentProfile.isRemoteUrl(trimmed)) {
      return AppNetworkImage(
        imageUrl: trimmed,
        width: 36,
        height: 36,
        fit: BoxFit.cover,
        borderRadius: BorderRadius.circular(8),
        errorWidget: (_, _, _) => _fallback(colors),
      );
    }
    if (AppLocalImage.canDisplay(trimmed)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AppLocalImage(
          path: trimmed,
          width: 36,
          height: 36,
          fit: BoxFit.cover,
          cacheWidth: 120,
          cacheHeight: 120,
          errorBuilder: (_, _, _) => _fallback(colors),
        ),
      );
    }
    return _fallback(colors);
  }

  Widget _fallback(AppColorScheme colors) => AkarSvgIcon(
    doc.isPhotoDocument ? AkarIconName.gallery : AkarIconName.dokumen,
    style: AkarIconStyle.bulk,
    size: 22,
    color: colors.primaryDark,
  );
}
