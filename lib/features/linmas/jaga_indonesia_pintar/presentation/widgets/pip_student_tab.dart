import 'dart:io';

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/fullscreen_image_viewer.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:material_ui/material_ui.dart';

class PipStudentTab extends StatelessWidget {
  final PipAssistanceRecord record;
  final VoidCallback onContinueToForm;
  final VoidCallback onEditStudent;

  const PipStudentTab({
    super.key,
    required this.record,
    required this.onContinueToForm,
    required this.onEditStudent,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final student = record.student;

    if (student == null) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        child: _buildEmptyState(colors),
      );
    }

    final requiredDocs = record.requiredDocuments;
    final uploadedCount = student.uploadedCountFor(requiredDocs);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildIdentityCard(colors, student),
          const SizedBox(height: 14),
          _buildInfoCard(colors, 'Data Sekolah', [
            (AkarIconName.jagaIndonesiaPintar, 'Sekolah', student.schoolName),
            (AkarIconName.lainnya, 'Jenjang', student.educationLevel),
            (AkarIconName.dokumen, 'Kelas', 'Kelas ${student.gradeClass}'),
          ]),
          const SizedBox(height: 14),
          _buildInfoCard(colors, 'Data Orang Tua / Wali', [
            (AkarIconName.dataSiswa, 'Nama', student.parentName),
            (AkarIconName.phone, 'No. HP', student.parentPhone),
          ]),
          const SizedBox(height: 14),
          _buildDocumentsCard(
            colors,
            student,
            requiredDocs,
            uploadedCount,
          ),
          if (record.canEditStudent) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: onEditStudent,
                style: OutlinedButton.styleFrom(
                  backgroundColor: colors.surface,
                  foregroundColor: colors.primaryDark,
                  side: BorderSide(color: colors.primaryBorder, width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: AkarSvgIcon(
                  AkarIconName.edit,
                  style: AkarIconStyle.outline,
                  size: 18,
                  color: colors.primaryDark,
                ),
                label: const Text(
                  'Perbarui Data Siswa',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.infoLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.info.withValues(alpha: 0.25)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AkarSvgIcon(
                  AkarIconName.info,
                  style: AkarIconStyle.bulk,
                  size: 18,
                  color: colors.info,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pastikan data siswa dan dokumen sudah benar. Jika ada kesalahan data setelah Surat Keputusan terbit, segera hubungi sekolah atau instansi terkait.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppColorScheme colors) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: AkarSvgIcon(
              AkarIconName.dataSiswa,
              style: AkarIconStyle.bulk,
              size: 28,
              color: colors.primaryDark,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Data Siswa Belum Dilengkapi',
            textAlign: TextAlign.center,
            style: AppTextStyles.titleMedium.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Lengkapi data siswa, sekolah, orang tua/wali, serta dokumen wajib (Foto Anak, KK, Kartu Pelajar, SKTM, dan Surat Pernyataan Sekolah) untuk memproses bantuan PIP.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: onContinueToForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Lanjutkan Isi Data',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdentityCard(AppColorScheme colors, PipStudentProfile student) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Text(
              student.initials,
              style: AppTextStyles.titleLarge.copyWith(
                color: colors.primaryDark,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.studentName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'NISN: ${student.nisn}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                Text(
                  'NIK: ${student.nik}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    AppColorScheme colors,
    String title,
    List<(AkarIconName, String, String)> rows,
  ) {
    return Container(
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
            title,
            style: AppTextStyles.titleMedium.copyWith(
              color: colors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Row(
              children: [
                AkarSvgIcon(
                  rows[i].$1,
                  style: AkarIconStyle.outline,
                  size: 18,
                  color: colors.primaryDark,
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 68,
                  child: Text(
                    rows[i].$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    rows[i].$3,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: colors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDocumentsCard(
    AppColorScheme colors,
    PipStudentProfile student,
    List<PipDocumentType> requiredDocs,
    int uploadedCount,
  ) {
    final allDone = uploadedCount == requiredDocs.length;
    return Container(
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
                  'Dokumen Pendukung',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: colors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              JagaStatusBadge(
                label: '$uploadedCount/${requiredDocs.length} Lengkap',
                foregroundColor: allDone ? colors.success : colors.warningDark,
                backgroundColor: allDone
                    ? colors.successLight
                    : colors.warningLight,
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < requiredDocs.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _StudentDocumentRow(
              doc: requiredDocs[i],
              filePath: student.documents[requiredDocs[i]],
              fileName: student.displayFileNameFor(requiredDocs[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _StudentDocumentRow extends StatelessWidget {
  final PipDocumentType doc;
  final String? filePath;
  final String? fileName;

  const _StudentDocumentRow({
    required this.doc,
    required this.filePath,
    this.fileName,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasFile = filePath != null && filePath!.trim().isNotEmpty;

    return InkWell(
      onTap: hasFile
          ? () => FullscreenImageViewer.show(
              context,
              imagePathOrUrl: filePath!.trim(),
              title: doc.label,
            )
          : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          children: [
            _buildThumb(colors, hasFile),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasFile
                        ? ((fileName != null && fileName!.isNotEmpty)
                              ? 'Terunggah · $fileName'
                              : 'Terunggah')
                        : 'Belum diunggah',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: hasFile ? colors.success : colors.error,
                      fontWeight: FontWeight.w600,
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AkarSvgIcon(
              hasFile ? AkarIconName.cekStatus : AkarIconName.laporanInsidentil,
              style: AkarIconStyle.bold,
              size: 22,
              color: hasFile ? colors.success : colors.error,
              cutoutColor: colors.onPrimary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumb(AppColorScheme colors, bool hasFile) {
    if (hasFile) {
      final path = filePath!.trim();
      if (PipStudentProfile.isRemoteUrl(path)) {
        return AppNetworkImage(
          imageUrl: path,
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          borderRadius: BorderRadius.circular(8),
          errorWidget: (_, _, _) => _iconBox(colors),
        );
      }
      final file = File(path);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: AppLocalImage(
            path: file.path,
            width: 44,
            height: 44,
            fit: BoxFit.cover,
            cacheWidth: 140,
            cacheHeight: 140,
            errorBuilder: (_, _, _) => _iconBox(colors),
          ),
        );
      }
    }
    return _iconBox(colors);
  }

  Widget _iconBox(AppColorScheme colors) => Container(
    width: 44,
    height: 44,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: colors.primaryLight,
      borderRadius: BorderRadius.circular(8),
    ),
    child: AkarSvgIcon(
      doc.isPhotoDocument ? AkarIconName.gallery : AkarIconName.dokumen,
      style: AkarIconStyle.bulk,
      size: 22,
      color: colors.primaryDark,
    ),
  );
}
