import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/models/jaga_indonesia_pintar_models.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

class JipAppreciationFormPage extends StatefulWidget {
  final JagaLocationPickerCallback? locationPickerOverride;
  final JagaPhotoPickerCallback? pickPhotoOverride;

  const JipAppreciationFormPage({
    super.key,
    this.locationPickerOverride,
    this.pickPhotoOverride,
  });

  @override
  State<JipAppreciationFormPage> createState() =>
      _JipAppreciationFormPageState();
}

class _JipAppreciationFormPageState extends State<JipAppreciationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _schoolController = TextEditingController();
  final _locationController = TextEditingController();
  final _commentController = TextEditingController();

  int _rating = 5;
  LatLng? _coordinates;
  String? _photoPath;

  @override
  void dispose() {
    _schoolController.dispose();
    _locationController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    JagaIndonesiaPintarStore.instance.addAppreciation(
      schoolName: _schoolController.text.trim(),
      address: _locationController.text.trim(),
      rating: _rating,
      description: _commentController.text.trim(),
      latitude: _coordinates?.latitude,
      longitude: _coordinates?.longitude,
      photoPath: _photoPath,
    );
    AppToast.showSuccess(
      context,
      message: 'Apresiasi sekolah berhasil disimpan (menunggu moderasi).',
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppPageBar(title: 'Beri Apresiasi Sekolah'),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nama Sekolah',
                style: AppTextStyles.labelLarge.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _schoolController,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textPrimary,
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Nama sekolah wajib diisi'
                    : null,
                decoration: InputDecoration(
                  hintText: 'Cari atau ketik nama sekolah',
                  hintStyle: AppTextStyles.bodyMedium.copyWith(
                    color: colors.textHint,
                  ),
                  filled: true,
                  fillColor: colors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: colors.border),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              JagaLocationField(
                controller: _locationController,
                coordinates: _coordinates,
                label: 'Lokasi Sekolah',
                locationPickerOverride: widget.locationPickerOverride,
                onLocationPicked: (result) {
                  setState(() => _coordinates = result.position);
                },
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Lokasi sekolah wajib diisi'
                    : null,
              ),
              const SizedBox(height: 16),
              Text(
                'Penilaian Pelayanan',
                style: AppTextStyles.labelLarge.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: List.generate(5, (index) {
                  final star = index + 1;
                  final active = star <= _rating;
                  return IconButton(
                    tooltip: 'Bintang $star',
                    onPressed: () => setState(() => _rating = star),
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: Icon(
                      active ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 32,
                      color: active ? colors.warning : colors.textHint,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 12),
              Text(
                'Komentar / Ulasan Positif',
                style: AppTextStyles.labelLarge.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _commentController,
                maxLines: 4,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textPrimary,
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Ulasan wajib diisi'
                    : null,
                decoration: InputDecoration(
                  hintText: 'Ceritakan pelayanan terbaik yang diberikan sekolah',
                  hintStyle: AppTextStyles.bodyMedium.copyWith(
                    color: colors.textHint,
                  ),
                  filled: true,
                  fillColor: colors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: colors.border),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              JagaPhotoPickerField(
                photoPath: _photoPath,
                pickPhotoOverride: widget.pickPhotoOverride,
                onPhotoChanged: (path) => setState(() => _photoPath = path),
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
                'Kirim Apresiasi',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
