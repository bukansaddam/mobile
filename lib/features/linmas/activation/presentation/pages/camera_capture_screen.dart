import 'dart:io';

import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/utils/image_compress_helper.dart';
import 'package:akar/core/widgets/app_dialogs.dart';
import 'package:akar/web_demo/media/demo_media_picker_sheet.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:v_video_compressor/v_video_compressor.dart';

class CameraCaptureScreen {
  CameraCaptureScreen._();

  /// Membuka kamera perangkat HP secara langsung dan mengompres foto ke format WebP.
  static Future<String?> open(
    BuildContext context, {
    bool watermark = false,
    double? stampLatitude,
    double? stampLongitude,
    String? stampAddress,
  }) async {
    if (WebDemoConfig.isEnabled) {
      return DemoMediaPickerSheet.show(
        context,
        kind: WebDemoMediaKind.general,
      );
    }
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? photo = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (photo != null) {
        final compressedWebpFile = await ImageCompressHelper.compressToWebp(
          File(photo.path),
          watermark: watermark,
          includeGeoStamp: watermark,
          stampLatitude: stampLatitude,
          stampLongitude: stampLongitude,
          stampAddress: stampAddress,
          resolveDeviceLocationIfMissing: watermark,
        );
        return compressedWebpFile.path;
      }
      return null;
    } catch (e) {
      if (context.mounted) _showError(context, e);
      return null;
    }
  }

  /// Merekam video lewat kamera; hasil .mov atau berkas besar dikompres ke MP4.
  static Future<String?> openVideo(BuildContext context) async {
    if (WebDemoConfig.isEnabled) {
      return DemoMediaPickerSheet.show(
        context,
        kind: WebDemoMediaKind.video,
        allowVideo: true,
      );
    }
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? video = await picker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(minutes: 1),
      );
      if (video == null) return null;

      final file = File(video.path);
      FileSecurityUtils.validateVideoFile(file);

      if (!context.mounted) return null;

      // .mov iOS membawa rotation matrix yang memicu OSStatus -12784 saat diputar.
      final isMov = file.path.toLowerCase().endsWith('.mov');
      final isLarge = file.lengthSync() > 10 * 1024 * 1024;

      if (isMov || isLarge) {
        final compressed = await _compressToLimit(context, file);
        if (compressed != null) {
          return compressed;
        }
      }

      if (file.lengthSync() <= FileSecurityUtils.defaultMaxVideoSizeBytes) {
        return video.path;
      }
      return null;
    } on FileSecurityException catch (e) {
      if (context.mounted) _showError(context, e.message);
      return null;
    } catch (e) {
      if (context.mounted) _showError(context, e);
      return null;
    }
  }

  static Future<String?> _compressToLimit(
    BuildContext context,
    File original,
  ) async {
    _showCompressingDialog(context);
    final compressor = VVideoCompressor();
    try {
      for (final quality in [
        VVideoCompressQuality.medium,
        VVideoCompressQuality.low,
      ]) {
        final result = await compressor.compressVideo(
          original.path,
          VVideoCompressionConfig(
            quality: quality,
            deleteOriginal: false,
            fallbackToOriginalIfNotSmaller: false,
          ),
        );
        final compressedPath = result?.compressedFilePath ?? '';
        if (compressedPath.isEmpty) continue;
        final compressed = File(compressedPath);
        if (!compressed.existsSync()) continue;

        final isDistinctOutput =
            !(result?.usedOriginalFile ?? false) &&
            compressed.path != original.path;

        if (compressed.lengthSync() <=
            FileSecurityUtils.defaultMaxVideoSizeBytes) {
          final tempDir = await getTemporaryDirectory();
          final target = await compressed.copy(
            '${tempDir.path}/compressed_'
            '${DateTime.now().millisecondsSinceEpoch}.mp4',
          );
          if (isDistinctOutput) {
            await compressed.delete();
          }
          return target.path;
        }
        if (isDistinctOutput) {
          await compressed.delete();
        }
      }

      if (context.mounted) {
        _showError(
          context,
          'Video masih melebihi 100 MB setelah dikompres. '
          'Rekam dengan durasi lebih pendek.',
        );
      }
      return null;
    } catch (e) {
      if (context.mounted) _showError(context, 'Gagal mengompres video.');
      return null;
    } finally {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }
  }

  static void _showCompressingDialog(BuildContext context) {
    AppDialogs.showLoading(
      context,
      message: 'Mengompres video...',
      useRootNavigator: true,
    );
  }

  static void _showError(BuildContext context, Object error) {
    final colors = context.appColors;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Gagal membuka kamera perangkat: $error',
          style: TextStyle(color: colors.onErrorSolid),
        ),
        backgroundColor: colors.errorSolid,
      ),
    );
  }
}
