import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/models/jaga_indonesia_pintar_models.dart';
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

class PipStudentFormPage extends StatefulWidget {
  final PipStudentProfile? initialProfile;
  final String? defaultParentName;
  final String? defaultParentPhone;
  final PipDocumentPickerCallback? pickDocumentOverride;

  const PipStudentFormPage({
    super.key,
    this.initialProfile,
    this.defaultParentName,
    this.defaultParentPhone,
    this.pickDocumentOverride,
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

  int _currentStep = 0;
  bool _showDocumentErrors = false;
  bool _isSubmitting = false;

  bool get _isEditing => widget.initialProfile != null;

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
      } catch (_) {
        // Abaikan jika AuthBloc tidak tersedia di pohon widget (mis. unit/widget test).
      }
    }

    _parentNameController = TextEditingController(text: defaultParentName);
    _parentPhoneController = TextEditingController(text: defaultParentPhone);

    _educationLevel = initial?.educationLevel ?? 'SD';
    final grades = PipAssistanceStore.gradesForLevel(_educationLevel);
    _gradeClass = (initial != null && grades.contains(initial.gradeClass))
        ? initial.gradeClass
        : grades.first;
    _documents = Map<PipDocumentType, String>.from(initial?.documents ?? {});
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

  void _onLevelChanged(String level) {
    final grades = PipAssistanceStore.gradesForLevel(level);
    setState(() {
      _educationLevel = level;
      if (!grades.contains(_gradeClass)) {
        _gradeClass = grades.first;
      }
    });
  }

  void _goToDocumentsStep() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_step1FormKey.currentState?.validate() ?? false)) return;
    setState(() => _currentStep = 1);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _backToStudentStep() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _currentStep = 0);
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  int get _uploadedCount => PipDocumentType.values
      .where((doc) => (_documents[doc]?.trim().isNotEmpty ?? false))
      .length;

  void _submit() {
    if (_isSubmitting) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final hasAllDocs = _uploadedCount == PipDocumentType.values.length;
    if (!hasAllDocs) {
      setState(() => _showDocumentErrors = true);
      AppToast.showError(
        context,
        message: 'Lengkapi keempat dokumen wajib terlebih dahulu.',
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final profile = PipStudentProfile(
      studentName: _studentNameController.text.trim(),
      nisn: _nisnController.text.trim(),
      nik: _nikController.text.trim(),
      schoolName: _schoolNameController.text.trim(),
      educationLevel: _educationLevel,
      gradeClass: _gradeClass,
      parentName: _parentNameController.text.trim(),
      parentPhone: _parentPhoneController.text.trim(),
      documents: Map<PipDocumentType, String>.unmodifiable(_documents),
      submittedAt: DateTime.now(),
    );

    if (_isEditing) {
      PipAssistanceStore.instance.updateStudentProfile(profile);
      AppToast.showSuccess(
        context,
        message: 'Data siswa berhasil diperbarui.',
      );
    } else {
      PipAssistanceStore.instance.submitStudentProfile(profile);
      AppToast.showSuccess(
        context,
        message:
            'Data siswa valid dan terkirim. Menunggu Surat Keputusan (SK).',
      );
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final grades = PipAssistanceStore.gradesForLevel(_educationLevel);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppPageBar(
        title: _isEditing ? 'Perbarui Data Siswa' : 'Lengkapi Data Anak PIP',
      ),
      body: Column(
        children: [
          _PipStepHeader(currentStep: _currentStep),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: _currentStep == 0
                  ? Form(
                      key: _step1FormKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FormSectionCard(
                            title: 'Data Siswa',
                            icon: Icons.person_outline_rounded,
                            children: [
                              _PipTextField(
                                label: 'Nama Lengkap Siswa',
                                controller: _studentNameController,
                                hintText: 'Sesuai Kartu Keluarga atau ijazah',
                                textCapitalization: TextCapitalization.words,
                                validator: (value) {
                                  final v = value?.trim() ?? '';
                                  if (v.isEmpty) {
                                    return 'Nama siswa wajib diisi';
                                  }
                                  if (v.length < 3) {
                                    return 'Nama siswa minimal 3 karakter';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              _PipTextField(
                                label: 'NISN (10 digit)',
                                controller: _nisnController,
                                hintText: 'Masukkan 10 digit nomor NISN',
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                validator: (value) {
                                  final v = value?.trim() ?? '';
                                  if (v.isEmpty) return 'NISN wajib diisi';
                                  if (v.length != 10) {
                                    return 'NISN harus tepat 10 digit angka';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              _PipTextField(
                                label: 'NIK Siswa (16 digit)',
                                controller: _nikController,
                                hintText: 'Masukkan 16 digit NIK siswa pada KK',
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(16),
                                ],
                                validator: (value) {
                                  final v = value?.trim() ?? '';
                                  if (v.isEmpty) {
                                    return 'NIK siswa wajib diisi';
                                  }
                                  if (v.length != 16) {
                                    return 'NIK siswa harus tepat 16 digit angka';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _FormSectionCard(
                            title: 'Data Sekolah',
                            icon: Icons.school_outlined,
                            children: [
                              _PipTextField(
                                label: 'Nama Sekolah',
                                controller: _schoolNameController,
                                hintText: 'Masukkan nama lengkap sekolah',
                                textCapitalization: TextCapitalization.words,
                                validator: (value) =>
                                    (value == null || value.trim().isEmpty)
                                    ? 'Nama sekolah wajib diisi'
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Jenjang Pendidikan',
                                style: AppTextStyles.labelLarge.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: PipAssistanceStore.educationLevels
                                    .map((level) {
                                      final selected =
                                          _educationLevel == level;
                                      return ChoiceChip(
                                        label: Text(level),
                                        selected: selected,
                                        onSelected: (_) =>
                                            _onLevelChanged(level),
                                      );
                                    })
                                    .toList(),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Kelas',
                                style: AppTextStyles.labelLarge.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                initialValue: _gradeClass,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: colors.surfaceVariant,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: colors.border,
                                    ),
                                  ),
                                ),
                                items: grades
                                    .map(
                                      (grade) => DropdownMenuItem<String>(
                                        value: grade,
                                        child: Text('Kelas $grade'),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _gradeClass = value);
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _FormSectionCard(
                            title: 'Data Orang Tua / Wali',
                            icon: Icons.family_restroom_rounded,
                            children: [
                              _PipTextField(
                                label: 'Nama Orang Tua / Wali',
                                controller: _parentNameController,
                                hintText: 'Nama petugas atau wali siswa',
                                textCapitalization: TextCapitalization.words,
                                validator: (value) =>
                                    (value == null || value.trim().isEmpty)
                                    ? 'Nama orang tua / wali wajib diisi'
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              _PipTextField(
                                label: 'Nomor HP Aktif',
                                controller: _parentPhoneController,
                                hintText: 'Nomor telepon / WhatsApp aktif',
                                keyboardType: TextInputType.phone,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(15),
                                ],
                                validator: (value) {
                                  final v = value?.trim() ?? '';
                                  if (v.isEmpty) {
                                    return 'Nomor HP wajib diisi';
                                  }
                                  if (v.length < 9) {
                                    return 'Nomor HP minimal 9 digit';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: colors.primaryLight,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: colors.primaryBorder),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.description_outlined,
                                color: colors.primaryDark,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Dokumen Wajib ($_uploadedCount/${PipDocumentType.values.length} terunggah)',
                                      style: AppTextStyles.titleMedium.copyWith(
                                        fontSize: 14,
                                        color: colors.primaryDark,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Seluruh 4 dokumen wajib dilampirkan agar data anak dapat divalidasi.',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        ...PipDocumentType.values.map((docType) {
                          final currentPath = _documents[docType];
                          final hasError =
                              _showDocumentErrors &&
                              (currentPath == null ||
                                  currentPath.trim().isEmpty);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _PipDocumentCard(
                              docType: docType,
                              photoPath: currentPath,
                              showMissingError: hasError,
                              pickPhotoOverride:
                                  widget.pickDocumentOverride == null
                                  ? null
                                  : (ctx, source) =>
                                        widget.pickDocumentOverride!(
                                          ctx,
                                          docType,
                                          source,
                                        ),
                              onChanged: (path) {
                                setState(() {
                                  if (path == null || path.trim().isEmpty) {
                                    _documents.remove(docType);
                                  } else {
                                    _documents[docType] = path;
                                  }
                                });
                              },
                            ),
                          );
                        }),
                      ],
                    ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.border)),
          ),
          child: _currentStep == 0
              ? SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _goToDocumentsStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Lanjut ke Dokumen',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              : Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: OutlinedButton(
                          onPressed: _backToStudentStep,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 50),
                            side: BorderSide(color: colors.borderStrong),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'Kembali',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 50),
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            _isEditing
                                ? 'Simpan Perubahan'
                                : 'Kirim Data Siswa',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _PipStepHeader extends StatelessWidget {
  final int currentStep;

  const _PipStepHeader({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StepPill(
              stepNumber: 1,
              title: 'Data Siswa',
              isActive: currentStep == 0,
              isCompleted: currentStep > 0,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: colors.textMuted,
            ),
          ),
          Expanded(
            child: _StepPill(
              stepNumber: 2,
              title: '4 Dokumen Wajib',
              isActive: currentStep == 1,
              isCompleted: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepPill extends StatelessWidget {
  final int stepNumber;
  final String title;
  final bool isActive;
  final bool isCompleted;

  const _StepPill({
    required this.stepNumber,
    required this.title,
    required this.isActive,
    required this.isCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bgColor = isActive || isCompleted
        ? colors.primaryLight
        : colors.surfaceVariant;
    final fgColor = isActive || isCompleted
        ? colors.primaryDark
        : colors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? colors.primary : colors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isActive || isCompleted ? colors.primary : colors.border,
              shape: BoxShape.circle,
            ),
            child: isCompleted
                ? Icon(Icons.check_rounded, size: 14, color: colors.onPrimary)
                : Text(
                    '$stepNumber',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: isActive ? colors.onPrimary : colors.textSecondary,
                    ),
                  ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fgColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _FormSectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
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
              Icon(icon, size: 18, color: colors.primaryDark),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _PipTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hintText;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;

  const _PipTextField({
    required this.label,
    required this.controller,
    required this.hintText,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelLarge.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          inputFormatters: inputFormatters,
          validator: validator,
          decoration: InputDecoration(
            hintText: hintText,
            filled: true,
            fillColor: colors.surfaceVariant,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.border),
            ),
          ),
        ),
      ],
    );
  }
}

class _PipDocumentCard extends StatelessWidget {
  final PipDocumentType docType;
  final String? photoPath;
  final bool showMissingError;
  final JagaPhotoPickerCallback? pickPhotoOverride;
  final ValueChanged<String?> onChanged;

  const _PipDocumentCard({
    required this.docType,
    required this.photoPath,
    required this.showMissingError,
    required this.onChanged,
    this.pickPhotoOverride,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isUploaded = photoPath != null && photoPath!.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: showMissingError
              ? colors.error
              : isUploaded
              ? colors.primaryBorder
              : colors.border,
          width: showMissingError ? 1.4 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  docType.helperText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              JagaStatusBadge(
                label: isUploaded ? 'Terunggah' : 'Wajib',
                foregroundColor: isUploaded
                    ? colors.success
                    : showMissingError
                    ? colors.errorDark
                    : colors.warningDark,
                backgroundColor: isUploaded
                    ? colors.successLight
                    : showMissingError
                    ? colors.errorLight
                    : colors.warningLight,
              ),
            ],
          ),
          const SizedBox(height: 8),
          JagaPhotoPickerField(
            label: docType.label,
            photoPath: photoPath,
            pickPhotoOverride: pickPhotoOverride,
            onPhotoChanged: onChanged,
          ),
          if (showMissingError) ...[
            const SizedBox(height: 6),
            Text(
              '${docType.label} wajib dilampirkan.',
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
