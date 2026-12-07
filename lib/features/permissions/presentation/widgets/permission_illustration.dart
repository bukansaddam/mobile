import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/permissions/domain/entities/app_permission_type.dart';
import 'package:material_ui/material_ui.dart';

class PermissionIllustration extends StatelessWidget {
  final AppPermissionType type;
  final double height;

  const PermissionIllustration({
    super.key,
    required this.type,
    required this.height,
  });

  static String assetPathFor(AppPermissionType type) {
    switch (type) {
      case AppPermissionType.locationWhenInUse:
        return 'assets/permissions/permission_location.png';
      case AppPermissionType.locationAlways:
        return 'assets/permissions/permission_location_always.png';
      case AppPermissionType.camera:
        return 'assets/permissions/permission_camera.png';
      case AppPermissionType.microphone:
        return 'assets/permissions/permission_microphone.png';
      case AppPermissionType.notification:
        return 'assets/permissions/permission_notification.png';
    }
  }

  AkarIconName _fallbackIconFor(AppPermissionType type) {
    switch (type) {
      case AppPermissionType.locationWhenInUse:
        return AkarIconName.mapPin;
      case AppPermissionType.locationAlways:
        return AkarIconName.gps;
      case AppPermissionType.camera:
        return AkarIconName.camera;
      case AppPermissionType.microphone:
        return AkarIconName.mic;
      case AppPermissionType.notification:
        return AkarIconName.notification;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheHeight = (height * dpr).round().clamp(1, 1024);
    final groundWidth = height * 0.62;

    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: groundWidth,
            height: 16,
            decoration: BoxDecoration(
              color: colors.isDark
                  ? colors.surfaceElevated.withValues(alpha: 0.35)
                  : colors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.all(
                Radius.elliptical(groundWidth / 2, 8),
              ),
            ),
          ),
          Image.asset(
            assetPathFor(type),
            height: height,
            fit: BoxFit.contain,
            cacheHeight: cacheHeight,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Container(
                  width: 84,
                  height: 84,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.isDark ? colors.surface : colors.primaryLight,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: colors.primaryBorder),
                  ),
                  child: AkarSvgIcon(
                    _fallbackIconFor(type),
                    style: AkarIconStyle.bulk,
                    size: 40,
                    color: colors.primary,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
