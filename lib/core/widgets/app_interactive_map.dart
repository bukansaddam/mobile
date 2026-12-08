import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/web_demo/services/demo_location_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:latlong2/latlong.dart' as latlong;

/// Cross-platform interactive map widget.
///
/// On native mobile (`!WebDemoConfig.isEnabled && !forceWebDemoMode`), delegates
/// directly to [gmaps.GoogleMap] without altering existing mobile behavior.
///
/// On Web Demo (`WebDemoConfig.isEnabled || forceWebDemoMode`), renders a
/// `Stack` with a stylized light-editorial offline road-grid canvas underneath
/// a `FlutterMap` (`TileLayer` using OpenStreetMap tiles, `CircleLayer`,
/// `PolygonLayer`, `PolylineLayer`, `MarkerLayer`) and an attribution chip.
class AppInteractiveMap extends StatelessWidget {
  static const Key offlineGridKey = ValueKey('app_interactive_map_grid');

  final Key? googleMapKey;
  final gmaps.LatLng initialCenter;
  final double initialZoom;
  final Set<gmaps.Marker> markers;
  final Set<gmaps.Polygon> polygons;
  final Set<gmaps.Polyline> polylines;
  final Set<gmaps.Circle> circles;
  final void Function(gmaps.LatLng)? onTap;
  final bool interactive;
  final bool forceWebDemoMode;
  final Widget? tileErrorFallback;
  final MapController? webMapController;
  final VoidCallback? onWebMapReady;

  /// Safely moves [controller] without throwing [StateError] before map ready.
  static void safeMove(
    MapController controller,
    gmaps.LatLng target,
    double zoom,
  ) {
    try {
      controller.move(_toLatLong(target), zoom);
    } catch (_) {}
  }

  /// Safely fits [controller] to [points] bounds without throwing before map ready.
  static void safeFitBounds(
    MapController controller,
    List<gmaps.LatLng> points, {
    EdgeInsets padding = const EdgeInsets.all(48),
  }) {
    if (points.isEmpty) return;
    try {
      if (points.length == 1) {
        controller.move(_toLatLong(points.first), 17.0);
        return;
      }
      final bounds = LatLngBounds.fromPoints(
        points.map(_toLatLong).toList(growable: false),
      );
      controller.fitCamera(
        CameraFit.bounds(bounds: bounds, padding: padding),
      );
    } catch (_) {}
  }

  // GoogleMap pass-through properties for native mobile parity.
  final void Function(gmaps.GoogleMapController)? onMapCreated;
  final void Function(gmaps.CameraPosition)? onCameraMove;
  final VoidCallback? onCameraIdle;
  final gmaps.MapType mapType;
  final String? style;
  final EdgeInsets padding;
  final bool myLocationEnabled;
  final bool myLocationButtonEnabled;
  final bool zoomControlsEnabled;
  final bool compassEnabled;
  final bool mapToolbarEnabled;
  final bool scrollGesturesEnabled;
  final bool zoomGesturesEnabled;
  final bool rotateGesturesEnabled;
  final bool tiltGesturesEnabled;

  const AppInteractiveMap({
    super.key,
    this.googleMapKey,
    this.initialCenter = DemoLocationProvider.defaultLatLng,
    this.initialZoom = 15.0,
    this.markers = const {},
    this.polygons = const {},
    this.polylines = const {},
    this.circles = const {},
    this.onTap,
    this.interactive = true,
    this.forceWebDemoMode = false,
    this.tileErrorFallback,
    this.webMapController,
    this.onWebMapReady,
    this.onMapCreated,
    this.onCameraMove,
    this.onCameraIdle,
    this.mapType = gmaps.MapType.normal,
    this.style,
    this.padding = EdgeInsets.zero,
    this.myLocationEnabled = false,
    this.myLocationButtonEnabled = false,
    this.zoomControlsEnabled = false,
    this.compassEnabled = true,
    this.mapToolbarEnabled = false,
    this.scrollGesturesEnabled = true,
    this.zoomGesturesEnabled = true,
    this.rotateGesturesEnabled = true,
    this.tiltGesturesEnabled = true,
  });

  bool get _useWebDemoMap => WebDemoConfig.isEnabled || forceWebDemoMode;

  @override
  Widget build(BuildContext context) {
    if (!_useWebDemoMap) {
      return gmaps.GoogleMap(
        key: googleMapKey,
        padding: padding,
        initialCameraPosition: gmaps.CameraPosition(
          target: initialCenter,
          zoom: initialZoom,
        ),
        mapType: mapType,
        style: style,
        onMapCreated: onMapCreated,
        onCameraMove: onCameraMove,
        onCameraIdle: onCameraIdle,
        onTap: onTap,
        markers: markers,
        polygons: polygons,
        polylines: polylines,
        circles: circles,
        myLocationEnabled: myLocationEnabled,
        myLocationButtonEnabled: myLocationButtonEnabled,
        zoomControlsEnabled: zoomControlsEnabled,
        compassEnabled: compassEnabled,
        mapToolbarEnabled: mapToolbarEnabled,
        scrollGesturesEnabled: interactive && scrollGesturesEnabled,
        zoomGesturesEnabled: interactive && zoomGesturesEnabled,
        rotateGesturesEnabled: interactive && rotateGesturesEnabled,
        tiltGesturesEnabled: interactive && tiltGesturesEnabled,
      );
    }

    final colors = context.appColors;
    final center = _toLatLong(initialCenter);

    return Stack(
      children: [
        Positioned.fill(
          child:
              tileErrorFallback ??
              _OfflineEditorialMapGrid(
                key: offlineGridKey,
                colors: colors,
              ),
        ),
        FlutterMap(
          mapController: webMapController,
          options: MapOptions(
            initialCenter: center,
            initialZoom: initialZoom,
            backgroundColor: Colors.transparent,
            onMapReady: onWebMapReady,
            interactionOptions: InteractionOptions(
              flags: interactive ? InteractiveFlag.all : InteractiveFlag.none,
            ),
            onTap: onTap == null
                ? null
                : (_, point) => onTap!(_toGmapsLatLng(point)),
            onPositionChanged: onCameraMove == null
                ? null
                : (camera, _) => onCameraMove!(
                      gmaps.CameraPosition(
                        target: _toGmapsLatLng(camera.center),
                        zoom: camera.zoom,
                      ),
                    ),
            onMapEvent: onCameraIdle == null
                ? null
                : (event) {
                    if (event is MapEventMoveEnd ||
                        event is MapEventFlingAnimationEnd ||
                        event is MapEventDoubleTapZoomEnd) {
                      onCameraIdle!();
                    }
                  },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.akar.webdemo',
              errorTileCallback: (tile, error, stackTrace) {
                // Silently fall back to the stylized editorial grid beneath.
              },
            ),
            if (circles.isNotEmpty)
              CircleLayer(
                circles: circles
                    .map(
                      (c) => CircleMarker(
                        point: _toLatLong(c.center),
                        radius: c.radius,
                        useRadiusInMeter: true,
                        color: c.fillColor,
                        borderColor: c.strokeColor,
                        borderStrokeWidth: c.strokeWidth.toDouble(),
                      ),
                    )
                    .toList(growable: false),
              ),
            if (polygons.isNotEmpty)
              PolygonLayer(
                polygons: polygons
                    .where((p) => p.points.isNotEmpty)
                    .map(
                      (p) => Polygon(
                        points: p.points.map(_toLatLong).toList(growable: false),
                        color: p.fillColor,
                        borderColor: p.strokeColor,
                        borderStrokeWidth: p.strokeWidth.toDouble(),
                      ),
                    )
                    .toList(growable: false),
              ),
            if (polylines.isNotEmpty)
              PolylineLayer(
                polylines: polylines
                    .where((l) => l.points.isNotEmpty)
                    .map(
                      (l) => Polyline(
                        points: l.points.map(_toLatLong).toList(growable: false),
                        color: l.color,
                        strokeWidth: l.width.toDouble(),
                      ),
                    )
                    .toList(growable: false),
              ),
            if (markers.isNotEmpty)
              MarkerLayer(
                markers: markers
                    .map(
                      (m) => Marker(
                        point: _toLatLong(m.position),
                        width: 48,
                        height: 48,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: m.onTap,
                          child: Center(child: _DemoMapPin(colors: colors)),
                        ),
                      ),
                    )
                    .toList(growable: false),
              ),
          ],
        ),
        Positioned(
          right: 8,
          bottom: 8,
          child: IgnorePointer(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: colors.border),
              ),
              child: Text(
                '© OpenStreetMap',
                style: AppTextStyles.labelSmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static latlong.LatLng _toLatLong(gmaps.LatLng value) =>
      latlong.LatLng(value.latitude, value.longitude);

  static gmaps.LatLng _toGmapsLatLng(latlong.LatLng value) =>
      gmaps.LatLng(value.latitude, value.longitude);
}

class _DemoMapPin extends StatelessWidget {
  final AppColorScheme colors;

  const _DemoMapPin({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colors.primary,
        shape: BoxShape.circle,
        border: Border.all(color: colors.onPrimary, width: 2),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(
        Icons.location_on_rounded,
        color: colors.onPrimary,
        size: 18,
      ),
    );
  }
}

class _OfflineEditorialMapGrid extends StatelessWidget {
  final AppColorScheme colors;

  const _OfflineEditorialMapGrid({super.key, required this.colors});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _EditorialMapGridPainter(colors: colors),
      child: const SizedBox.expand(),
    );
  }
}

class _EditorialMapGridPainter extends CustomPainter {
  final AppColorScheme colors;

  const _EditorialMapGridPainter({required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = colors.background;
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Subtle green park blocks for light-editorial cartographic feel.
    final parkPaint = Paint()
      ..color = colors.primaryLight.withValues(alpha: 0.45);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.12,
          size.height * 0.18,
          size.width * 0.22,
          size.height * 0.16,
        ),
        const Radius.circular(12),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.64,
          size.height * 0.58,
          size.width * 0.24,
          size.height * 0.18,
        ),
        const Radius.circular(12),
      ),
      parkPaint,
    );

    // Fine parcel grid lines.
    final gridPaint = Paint()
      ..color = colors.border.withValues(alpha: 0.65)
      ..strokeWidth = 1.0;

    const step = 36.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Arterial road lines with subtle casing.
    final roadCasingPaint = Paint()
      ..color = colors.borderStrong.withValues(alpha: 0.35)
      ..strokeWidth = 9.0
      ..strokeCap = StrokeCap.round;
    final roadFillPaint = Paint()
      ..color = colors.surface
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    final roads = <(Offset, Offset)>[
      (Offset(0, size.height * 0.36), Offset(size.width, size.height * 0.32)),
      (Offset(0, size.height * 0.72), Offset(size.width, size.height * 0.76)),
      (Offset(size.width * 0.34, 0), Offset(size.width * 0.38, size.height)),
      (Offset(size.width * 0.70, 0), Offset(size.width * 0.66, size.height)),
    ];

    for (final (start, end) in roads) {
      canvas.drawLine(start, end, roadCasingPaint);
      canvas.drawLine(start, end, roadFillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _EditorialMapGridPainter oldDelegate) {
    return oldDelegate.colors != colors;
  }
}
