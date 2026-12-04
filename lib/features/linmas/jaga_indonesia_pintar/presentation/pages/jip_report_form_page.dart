import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/models/jaga_indonesia_pintar_models.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

class JipReportFormPage extends StatefulWidget {
  final JagaLocationPickerCallback? locationPickerOverride;
  final JagaPhotoPickerCallback? pickPhotoOverride;

  const JipReportFormPage({
    super.key,
    this.locationPickerOverride,
    this.pickPhotoOverride,
  });

  @override
  State<JipReportFormPage> createState() => _JipReportFormPageState();
}

class _JipReportFormPageState extends State<JipReportFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _schoolController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  String _violationType = JagaIndonesiaPintarStore.violationOptions.first;
  String _severity = 'Sedang';
  LatLng? _coordinates;
  String? _photoPath;
  bool _isAnonymous = false;

  @override
  void dispose() {
    _schoolController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    JagaIndonesiaPintarStore.instance.addReport(
      violationType: _violationType,
      severity: _severity,
      schoolName: _schoolController.text.trim(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      address: _locationController.text.trim(),
      isAnonymous: _isAnonymous,
      latitude: _coordinates?.latitude,
      longitude: _coordinates?.longitude,
      photoPath: _photoPath,
    );
    AppToast.showSuccess(
      context,
      message: 'Laporan pendidikan berhasil disimpan (pratinjau lokal).',
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppPageBar(title: 'Buat Laporan Pendidikan'),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jenis Pelanggaran',
                style: AppTextStyles.labelLarge.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _violationType,
                isExpanded: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: colors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: colors.border),
                  ),
                ),
                items: JagaIndonesiaPintarStore.violationOptions
                    .map(
                      (option) => DropdownMenuItem<String>(
                        value: option,
                        child: Text(
                          option,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _violationType = value);
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Tingkat Keparahan',
                style: AppTextStyles.labelLarge.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: JagaIndonesiaPintarStore.severityOptions.map((level) {
                  final selected = _severity == level;
                  return ChoiceChip(
                    label: Text(level),
                    selected: selected,
                    onSelected: (_) => setState(() => _severity = level),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              _LabeledFormField(
                label: 'Nama Sekolah',
                controller: _schoolController,
                hintText: 'Contoh: SDN 01 Sukajadi',
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Nama sekolah wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              _LabeledFormField(
                label: 'Judul Laporan',
                controller: _titleController,
                hintText: 'Ringkasan singkat laporan',
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Judul laporan wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              _LabeledFormField(
                label: 'Deskripsi Kejadian',
                controller: _descriptionController,
                hintText: 'Jelaskan kronologi kejadian secara jelas dan jujur',
                maxLines: 4,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Deskripsi kejadian wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              JagaLocationField(
                controller: _locationController,
                coordinates: _coordinates,
                locationPickerOverride: widget.locationPickerOverride,
                onLocationPicked: (result) {
                  setState(() => _coordinates = result.position);
                },
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Lokasi kejadian wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              JagaPhotoPickerField(
                photoPath: _photoPath,
                pickPhotoOverride: widget.pickPhotoOverride,
                onPhotoChanged: (path) => setState(() => _photoPath = path),
              ),
              const SizedBox(height: 16),
              Material(
                color: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: colors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: SwitchListTile(
                  value: _isAnonymous,
                  onChanged: (val) => setState(() => _isAnonymous = val),
                  title: Text(
                    'Kirim secara Anonim',
                    style: AppTextStyles.titleMedium.copyWith(
                      fontSize: 14,
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    'Identitas pelapor dirahasiakan ke publik',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Kirim Laporan',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledFormField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hintText;
  final int maxLines;
  final FormFieldValidator<String>? validator;

  const _LabeledFormField({
    required this.label,
    required this.controller,
    required this.hintText,
    this.maxLines = 1,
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
          maxLines: maxLines,
          validator: validator,
          style: AppTextStyles.bodyMedium.copyWith(color: colors.textPrimary),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: colors.textHint,
            ),
            filled: true,
            fillColor: colors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
