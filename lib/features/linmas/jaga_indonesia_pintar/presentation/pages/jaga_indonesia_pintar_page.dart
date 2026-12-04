import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/app_page_bar.dart';
import 'package:akar/core/widgets/jaga_demo_widgets.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/models/jaga_indonesia_pintar_models.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/jip_appreciation_form_page.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/jip_report_form_page.dart';
import 'package:material_ui/material_ui.dart';

class JagaIndonesiaPintarPage extends StatefulWidget {
  final JagaLocationPickerCallback? locationPickerOverride;
  final JagaPhotoPickerCallback? pickPhotoOverride;

  const JagaIndonesiaPintarPage({
    super.key,
    this.locationPickerOverride,
    this.pickPhotoOverride,
  });

  @override
  State<JagaIndonesiaPintarPage> createState() =>
      _JagaIndonesiaPintarPageState();
}

class _JagaIndonesiaPintarPageState extends State<JagaIndonesiaPintarPage> {
  String _selectedFilter = 'Semua';

  void _showPipTermsSheet(BuildContext context) {
    final colors = context.appColors;
    const notice = PipEligibilityNotice.sample;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.borderStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              JagaStatusBadge(
                label: 'Contoh Informasi PIP',
                foregroundColor: colors.warningDark,
                backgroundColor: colors.warningLight,
              ),
              const SizedBox(height: 10),
              Text(
                'Syarat & Ketentuan PIP',
                style: AppTextStyles.headlineSmall.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                notice.childSummary,
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              ...List.generate(notice.termsAndConditions.length, (index) {
                final text = notice.termsAndConditions[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: colors.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          text,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: colors.textPrimary,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openReportForm(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => JipReportFormPage(
          locationPickerOverride: widget.locationPickerOverride,
          pickPhotoOverride: widget.pickPhotoOverride,
        ),
      ),
    );
  }

  Future<void> _openAppreciationForm(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => JipAppreciationFormPage(
          locationPickerOverride: widget.locationPickerOverride,
          pickPhotoOverride: widget.pickPhotoOverride,
        ),
      ),
    );
  }

  void _openItemDetail(BuildContext context, JipReportItem item) {
    final colors = context.appColors;
    final isReport = item.type == JipEntryType.report;
    JagaDetailSheet.show(
      context,
      title: item.title,
      badgeLabel: item.statusLabel,
      badgeForeground: isReport ? colors.info : colors.success,
      badgeBackground: isReport ? colors.infoLight : colors.successLight,
      isSample: item.isSample,
      photoPath: item.photoPath,
      entries: [
        JagaDetailEntry(label: 'Kode Tiket', value: item.ticketCode),
        JagaDetailEntry(
          label: 'Jenis',
          value: isReport ? 'Pelaporan Pendidikan' : 'Apresiasi Sekolah',
        ),
        JagaDetailEntry(label: 'Sekolah', value: item.schoolName),
        if (isReport) ...[
          JagaDetailEntry(label: 'Kategori', value: item.violationType),
          JagaDetailEntry(label: 'Tingkat Keparahan', value: item.severity),
          JagaDetailEntry(
            label: 'Identitas Pelapor',
            value: item.isAnonymous
                ? 'Anonim (dirahasiakan ke publik)'
                : 'Terdaftar atas akun petugas',
          ),
        ] else if (item.rating != null)
          JagaDetailEntry(
            label: 'Penilaian',
            value: '${item.rating} dari 5 Bintang',
          ),
        JagaDetailEntry(label: 'Lokasi', value: item.address),
        if (item.latitude != null && item.longitude != null)
          JagaDetailEntry(
            label: 'Koordinat',
            value:
                '${item.latitude!.toStringAsFixed(5)}, ${item.longitude!.toStringAsFixed(5)}',
          ),
        JagaDetailEntry(label: 'Keterangan', value: item.description),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: const AppPageBar(title: 'Jaga Indonesia Pintar'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const JagaPreviewBanner(),
              const SizedBox(height: 14),
              _PipNoticeCard(onTapTerms: () => _showPipTermsSheet(context)),
              const SizedBox(height: 18),
              Text(
                'Aksi Cepat',
                style: AppTextStyles.titleMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      title: 'Pelaporan',
                      subtitle: 'Bantu beri solusi untuk pendidikan',
                      icon: Icons.report_outlined,
                      accentColor: colors.error,
                      accentBg: colors.errorLight,
                      onTap: () => _openReportForm(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionCard(
                      title: 'Apresiasi Sekolah',
                      subtitle: 'Berikan ulasan pelayanan terbaik',
                      icon: Icons.star_outline_rounded,
                      accentColor: colors.primaryDark,
                      accentBg: colors.primaryLight,
                      onTap: () => _openAppreciationForm(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Riwayat Tiket & Ulasan',
                style: AppTextStyles.titleMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              JagaFilterBar(
                options: const ['Semua', 'Pelaporan', 'Apresiasi'],
                selected: _selectedFilter,
                onSelected: (value) => setState(() => _selectedFilter = value),
              ),
              const SizedBox(height: 10),
              ValueListenableBuilder<List<JipReportItem>>(
                valueListenable: JagaIndonesiaPintarStore.instance,
                builder: (context, items, _) {
                  final filtered = items.where((item) {
                    if (_selectedFilter == 'Pelaporan') {
                      return item.type == JipEntryType.report;
                    }
                    if (_selectedFilter == 'Apresiasi') {
                      return item.type == JipEntryType.appreciation;
                    }
                    return true;
                  }).toList();

                  if (filtered.isEmpty) {
                    return JagaEmptyFilterView(
                      message: 'Belum ada data pada kategori ini.',
                      onReset: () => setState(() => _selectedFilter = 'Semua'),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => _JipHistoryCard(
                      item: filtered[index],
                      onTap: () => _openItemDetail(context, filtered[index]),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PipNoticeCard extends StatelessWidget {
  final VoidCallback onTapTerms;

  const _PipNoticeCard({required this.onTapTerms});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    const notice = PipEligibilityNotice.sample;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.primaryBorder, width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.school_rounded,
                  color: colors.primaryDark,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JagaStatusBadge(
                      label: 'Contoh',
                      foregroundColor: colors.warningDark,
                      backgroundColor: colors.warningLight,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notice.title,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            notice.summary,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: onTapTerms,
              icon: Icon(
                Icons.description_outlined,
                size: 18,
                color: colors.primaryDark,
              ),
              label: Text(
                'Lihat Syarat & Ketentuan',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: colors.primaryDark,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: colors.primaryBorder),
                backgroundColor: colors.primaryLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color accentBg;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.accentBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 126),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accentBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleMedium.copyWith(
                  fontSize: 14,
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JipHistoryCard extends StatelessWidget {
  final JipReportItem item;
  final VoidCallback onTap;

  const _JipHistoryCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isReport = item.type == JipEntryType.report;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  JagaStatusBadge(
                    label: item.ticketCode,
                    foregroundColor: colors.textSecondary,
                    backgroundColor: colors.surfaceVariant,
                  ),
                  JagaStatusBadge(
                    label: item.statusLabel,
                    foregroundColor: isReport ? colors.info : colors.success,
                    backgroundColor: isReport
                        ? colors.infoLight
                        : colors.successLight,
                  ),
                  if (item.isSample)
                    JagaStatusBadge(
                      label: 'Contoh',
                      foregroundColor: colors.warningDark,
                      backgroundColor: colors.warningLight,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.titleMedium.copyWith(
                  fontSize: 14,
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${item.schoolName} • ${item.address}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
