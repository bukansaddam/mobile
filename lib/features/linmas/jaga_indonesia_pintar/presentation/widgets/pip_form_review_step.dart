import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/widgets/pip_form_section_card.dart';
import 'package:material_ui/material_ui.dart';

/// Langkah 3 Review Data Anak PIP mengikuti pola `JagaTanahReviewStep`:
/// satu `PipFormSectionCard` terpadu dengan sub-seksi bernomor, link `Ubah`,
/// label-nilai bertumpuk vertikal, daftar dokumen terunggah, dan pernyataan kebenaran.
class PipFormReviewStep extends StatelessWidget {
  final String studentName;
  final String nisn;
  final String nik;
  final String schoolName;
  final String educationLevel;
  final String gradeClass;
  final String parentName;
  final String parentPhone;
  final List<PipDocumentType> requiredDocuments;
  final Map<PipDocumentType, String> documents;
  final Map<PipDocumentType, String> documentFileNames;
  final ValueChanged<int> onEditStep;

  const PipFormReviewStep({
    super.key,
    required this.studentName,
    required this.nisn,
    required this.nik,
    required this.schoolName,
    required this.educationLevel,
    required this.gradeClass,
    required this.parentName,
    required this.parentPhone,
    required this.requiredDocuments,
    required this.documents,
    this.documentFileNames = const {},
    required this.onEditStep,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final uploadedCount = requiredDocuments
        .where((doc) => (documents[doc]?.trim().isNotEmpty ?? false))
        .length;
    final totalCount = requiredDocuments.length;
    final levelDisplay = PipEducationLevelOption.displayForCode(educationLevel);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PipFormSectionCard(
          title: 'Review Data Anak PIP',
          icon: AkarIconName.cekStatus,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ReviewSubHeader(
                title: '1. Data Siswa',
                onEdit: () => onEditStep(0),
              ),
              const SizedBox(height: 6),
              _ReviewKeyValue(label: 'Nama Lengkap Siswa', value: studentName),
              _ReviewKeyValue(label: 'NISN (10 digit)', value: nisn),
              _ReviewKeyValue(label: 'NIK Siswa (16 digit)', value: nik),
              const SizedBox(height: 6),
              Divider(height: 1, color: colors.divider),
              const SizedBox(height: 12),
              _ReviewSubHeader(
                title: '2. Data Sekolah & Orang Tua',
                onEdit: () => onEditStep(0),
              ),
              const SizedBox(height: 6),
              _ReviewKeyValue(label: 'Nama Sekolah', value: schoolName),
              _ReviewKeyValue(
                label: 'Jenjang & Kelas',
                value: '$levelDisplay · Kelas $gradeClass',
              ),
              _ReviewKeyValue(label: 'Orang Tua / Wali', value: parentName),
              _ReviewKeyValue(label: 'Nomor HP Aktif', value: parentPhone),
              const SizedBox(height: 6),
              Divider(height: 1, color: colors.divider),
              const SizedBox(height: 12),
              _ReviewSubHeader(
                title: '3. Dokumen Wajib ($uploadedCount/$totalCount Lengkap)',
                onEdit: () => onEditStep(1),
              ),
              const SizedBox(height: 8),
              for (final doc in requiredDocuments)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _ReviewDocumentRow(
                    doc: doc,
                    filePath: documents[doc] ?? '',
                    fileNameOverride: documentFileNames[doc],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: colors.primaryLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.primaryBorder, width: 1.2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: AkarSvgIcon(
                  AkarIconName.cekStatus,
                  style: AkarIconStyle.bold,
                  size: 20,
                  color: colors.primary,
                  cutoutColor: colors.onPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Saya menyatakan seluruh data anak, sekolah, orang tua/wali, serta dokumen wajib yang dilampirkan adalah benar dan sesuai dokumen asli.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewSubHeader extends StatelessWidget {
  final String title;
  final VoidCallback onEdit;

  const _ReviewSubHeader({required this.title, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.titleMedium.copyWith(
              color: colors.primaryDark,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        TextButton(
          onPressed: onEdit,
          style: TextButton.styleFrom(
            foregroundColor: colors.primaryDark,
            minimumSize: const Size(48, 36),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Ubah',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _ReviewKeyValue extends StatelessWidget {
  final String label;
  final String value;

  const _ReviewKeyValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value.isEmpty ? '-' : value,
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewDocumentRow extends StatelessWidget {
  final PipDocumentType doc;
  final String filePath;
  final String? fileNameOverride;

  const _ReviewDocumentRow({
    required this.doc,
    required this.filePath,
    this.fileNameOverride,
  });

  String get _fileName {
    final explicit = fileNameOverride?.trim();
    if (explicit != null && explicit.isNotEmpty) return explicit;
    final trimmed = filePath.trim();
    if (trimmed.isEmpty) return 'Belum diunggah';
    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.pathSegments.isNotEmpty) {
      final last = uri.pathSegments.last.trim();
      if (last.isNotEmpty) return last;
    }
    final segments = trimmed.split(RegExp(r'[/\\]'));
    return segments.isNotEmpty ? segments.last : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasFile = filePath.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: AkarSvgIcon(
              doc.isPhotoDocument ? AkarIconName.gallery : AkarIconName.dokumen,
              style: AkarIconStyle.bulk,
              size: 18,
              color: colors.primaryDark,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doc.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _fileName,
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
          const SizedBox(width: 8),
          AkarSvgIcon(
            hasFile ? AkarIconName.cekStatus : AkarIconName.laporanInsidentil,
            style: AkarIconStyle.bold,
            size: 20,
            color: hasFile ? colors.success : colors.error,
            cutoutColor: colors.onPrimary,
          ),
        ],
      ),
    );
  }
}
