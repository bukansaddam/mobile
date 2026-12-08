import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

/// Bottom sheet pemilih media khusus mode Web Demo interaktif.
///
/// Menyediakan opsi 1-klik untuk memakai aset contoh demo statis atau memilih
/// berkas langsung dari komputer pengguna via browser file picker.
class DemoMediaPickerSheet extends StatefulWidget {
  final WebDemoMediaKind kind;
  final bool allowVideo;

  const DemoMediaPickerSheet({
    super.key,
    required this.kind,
    this.allowVideo = false,
  });

  /// Menampilkan [DemoMediaPickerSheet] dan mengembalikan path virtual
  /// (`webdemo://mem/...`) atau path aset demo (`demo_assets/...`), atau `null`
  /// jika dibatalkan.
  static Future<String?> show(
    BuildContext context, {
    required WebDemoMediaKind kind,
    bool allowVideo = false,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DemoMediaPickerSheet(
        kind: kind,
        allowVideo: allowVideo,
      ),
    );
  }

  @override
  State<DemoMediaPickerSheet> createState() => _DemoMediaPickerSheetState();
}

class _DemoMediaPickerSheetState extends State<DemoMediaPickerSheet> {
  bool _isPicking = false;

  Future<void> _pickFromComputer({required bool asVideo}) async {
    if (_isPicking) return;
    setState(() => _isPicking = true);
    try {
      final picker = ImagePicker();
      final XFile? file = asVideo
          ? await picker.pickVideo(source: ImageSource.gallery)
          : await picker.pickImage(source: ImageSource.gallery);
      if (!mounted) return;
      if (file == null) {
        setState(() => _isPicking = false);
        return;
      }

      final bytes = await file.readAsBytes();
      final fallbackName = asVideo ? 'upload.mp4' : 'upload.jpg';
      final filename = file.name.trim().isNotEmpty ? file.name : fallbackName;
      final virtualPath = WebDemoMediaRegistry.instance.registerBytes(
        bytes: bytes,
        filename: filename,
      );
      if (!mounted) return;
      Navigator.of(context).pop(virtualPath);
    } catch (e, s) {
      AppLogger.e('[DEMO_MEDIA_PICKER] Gagal memilih berkas dari browser', e, s);
      if (mounted) {
        setState(() => _isPicking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final sampleLabel = widget.kind == WebDemoMediaKind.video || widget.allowVideo
        ? 'Gunakan Foto/Video Contoh Demo'
        : 'Gunakan Foto Contoh Demo';

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Pilih Media Demo',
                style: AppTextStyles.titleMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Gunakan contoh bawaan dengan 1 klik atau unggah berkas dari komputer Anda.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              _DemoPickerOptionTile(
                icon: AkarIconName.gallery,
                title: sampleLabel,
                subtitle: 'Langsung pakai aset contoh siap uji',
                enabled: !_isPicking,
                onTap: () {
                  final samplePath = WebDemoMediaRegistry.instance.samplePathFor(
                    widget.kind,
                  );
                  Navigator.of(context).pop(samplePath);
                },
              ),
              const SizedBox(height: 10),
              _DemoPickerOptionTile(
                icon: AkarIconName.cloudUpload,
                title: 'Pilih File dari Komputer',
                subtitle: widget.allowVideo
                    ? 'Pilih gambar dari perangkat Anda'
                    : 'Pilih foto JPG, PNG, atau WEBP',
                enabled: !_isPicking,
                isLoading: _isPicking,
                onTap: () => _pickFromComputer(
                  asVideo: widget.kind == WebDemoMediaKind.video,
                ),
              ),
              if (widget.allowVideo &&
                  widget.kind != WebDemoMediaKind.video) ...[
                const SizedBox(height: 10),
                _DemoPickerOptionTile(
                  icon: AkarIconName.video,
                  title: 'Pilih Video dari Komputer',
                  subtitle: 'Pilih video MP4, MOV, atau WEBM',
                  enabled: !_isPicking,
                  onTap: () => _pickFromComputer(asVideo: true),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoPickerOptionTile extends StatelessWidget {
  final AkarIconName icon;
  final String title;
  final String subtitle;
  final bool enabled;
  final bool isLoading;
  final VoidCallback onTap;

  const _DemoPickerOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.enabled,
    this.isLoading = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surfaceElevated,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: isLoading
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.primary,
                          ),
                        )
                      : AkarSvgIcon(
                          icon,
                          style: AkarIconStyle.bulk,
                          size: 20,
                          color: colors.primary,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AkarSvgIcon(
                AkarIconName.chevronRight,
                style: AkarIconStyle.outline,
                size: 18,
                color: colors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
