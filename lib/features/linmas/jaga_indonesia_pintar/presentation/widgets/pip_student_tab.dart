import 'dart:io';

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/models/jaga_indonesia_pintar_models.dart';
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
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        child: Container(
          width: double.infinity,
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
                decoration: BoxDecoration(
                  color: colors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_add_alt_1_outlined,
                  size: 28,
                  color: colors.primaryDark,
                ),
              ),
              const SizedBox(height: 14),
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
                'Lengkapi data siswa, sekolah, orang tua/wali, serta 4 dokumen wajib (KK, Kartu Pelajar, SKTM, dan Surat Pernyataan Sekolah) untuk memproses bantuan PIP.',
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
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: colors.primaryLight,
                  child: Text(
                    student.initials,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: colors.primaryDark,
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
                      const SizedBox(height: 4),
                      Text(
                        'NISN: ${student.nisn}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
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
          ),
          const SizedBox(height: 14),
          _InfoGroupCard(
            title: 'Data Sekolah',
            rows: [
              _InfoRowData(
                icon: Icons.school_outlined,
                label: 'Sekolah',
                value: student.schoolName,
              ),
              _InfoRowData(
                icon: Icons.layers_outlined,
                label: 'Jenjang',
                value: student.educationLevel,
              ),
              _InfoRowData(
                icon: Icons.class_outlined,
                label: 'Kelas',
                value: 'Kelas ${student.gradeClass}',
              ),
            ],
          ),
          const SizedBox(height: 14),
          _InfoGroupCard(
            title: 'Data Orang Tua / Wali',
            rows: [
              _InfoRowData(
                icon: Icons.person_outline_rounded,
                label: 'Nama',
                value: student.parentName,
              ),
              _InfoRowData(
                icon: Icons.phone_outlined,
                label: 'No. HP',
                value: student.parentPhone,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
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
                        style: AppTextStyles.titleMedium.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    JagaStatusBadge(
                      label:
                          '${student.documents.length}/${PipDocumentType.values.length} Lengkap',
                      foregroundColor: colors.success,
                      backgroundColor: colors.successLight,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...PipDocumentType.values.map((docType) {
                  final path = student.documents[docType];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _UploadedDocumentTile(
                      docType: docType,
                      filePath: path,
                    ),
                  );
                }),
              ],
            ),
          ),
          if (record.canEditStudent) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: onEditStudent,
                icon: Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: colors.primaryDark,
                ),
                label: Text(
                  'Perbarui Data Siswa',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: colors.primaryDark,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: colors.primaryBorder),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.infoLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.info.withValues(alpha: 0.25)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: colors.info),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pastikan data siswa dan dokumen sudah benar. Jika ada kesalahan data setelah Surat Keputusan terbit, segera hubungi sekolah atau instansi terkait.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.textPrimary,
                      height: 1.35,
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
}

class _InfoRowData {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRowData({
    required this.icon,
    required this.label,
    required this.value,
  });
}

class _InfoGroupCard extends StatelessWidget {
  final String title;
  final List<_InfoRowData> rows;

  const _InfoGroupCard({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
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
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(rows.length, (index) {
            final row = rows[index];
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == rows.length - 1 ? 0 : 10,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(row.icon, size: 18, color: colors.primaryDark),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 72,
                    child: Text(
                      row.label,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      row.value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _UploadedDocumentTile extends StatelessWidget {
  final PipDocumentType docType;
  final String? filePath;

  const _UploadedDocumentTile({
    required this.docType,
    required this.filePath,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasFile = filePath != null && filePath!.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: hasFile
                ? Image.file(
                    File(filePath!),
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 44,
                      height: 44,
                      color: colors.primaryLight,
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.description_outlined,
                        size: 20,
                        color: colors.primaryDark,
                      ),
                    ),
                  )
                : Container(
                    width: 44,
                    height: 44,
                    color: colors.errorLight,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.warning_amber_rounded,
                      size: 20,
                      color: colors.error,
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  docType.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 13,
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hasFile ? 'Terunggah' : 'Belum diunggah',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: hasFile ? colors.success : colors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            hasFile
                ? Icons.check_circle_rounded
                : Icons.error_outline_rounded,
            size: 20,
            color: hasFile ? colors.success : colors.error,
          ),
        ],
      ),
    );
  }
}
