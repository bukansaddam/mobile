import 'package:akar/core/widgets/app_interactive_map.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

void main() {
  group('AppInteractiveMap (Web Demo mode)', () {
    const defaultCenter = gmaps.LatLng(-6.9175, 107.6191);

    testWidgets(
      'renders FlutterMap with markers and polygon without GoogleMap platform errors',
      (tester) async {
        final markers = {
          const gmaps.Marker(
            markerId: gmaps.MarkerId('m1'),
            position: defaultCenter,
          ),
        };
        final polygons = {
          const gmaps.Polygon(
            polygonId: gmaps.PolygonId('p1'),
            points: [
              gmaps.LatLng(-6.9170, 107.6185),
              gmaps.LatLng(-6.9170, 107.6195),
              gmaps.LatLng(-6.9180, 107.6195),
            ],
            strokeWidth: 2,
          ),
        };

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 400,
                child: AppInteractiveMap(
                  forceWebDemoMode: true,
                  initialCenter: defaultCenter,
                  initialZoom: 16,
                  markers: markers,
                  polygons: polygons,
                ),
              ),
            ),
          ),
        );

        expect(find.byType(FlutterMap), findsOneWidget);
        expect(find.byType(TileLayer), findsOneWidget);
        expect(find.byType(PolygonLayer), findsOneWidget);
        expect(find.byType(MarkerLayer), findsOneWidget);
        expect(find.byType(gmaps.GoogleMap), findsNothing);
        expect(find.text('© OpenStreetMap'), findsOneWidget);
      },
    );

    testWidgets(
      'always paints stylized offline grid fallback beneath TileLayer',
      (tester) async {
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 400,
                child: AppInteractiveMap(
                  forceWebDemoMode: true,
                  initialCenter: defaultCenter,
                ),
              ),
            ),
          ),
        );

        final gridFinder = find.byKey(AppInteractiveMap.offlineGridKey);
        expect(gridFinder, findsOneWidget);

        // Verify the grid fallback is painted underneath FlutterMap inside the Stack.
        final stack = tester.widget<Stack>(
          find.ancestor(
            of: gridFinder,
            matching: find.byType(Stack),
          ).first,
        );
        final gridIndex = stack.children.indexWhere(
          (w) => w.key == AppInteractiveMap.offlineGridKey ||
              (w is Positioned && w.child.key == AppInteractiveMap.offlineGridKey),
        );
        final mapIndex = stack.children.indexWhere(
          (w) => w is FlutterMap || (w is Positioned && w.child is FlutterMap),
        );
        expect(gridIndex, isNonNegative);
        expect(mapIndex, isNonNegative);
        expect(gridIndex, lessThan(mapIndex));
      },
    );

    testWidgets('invokes onTap with a valid LatLng when tapped', (tester) async {
      gmaps.LatLng? tappedLatLng;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 400,
              child: AppInteractiveMap(
                forceWebDemoMode: true,
                initialCenter: defaultCenter,
                initialZoom: 16,
                onTap: (latLng) => tappedLatLng = latLng,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(FlutterMap));
      await tester.pump(const Duration(milliseconds: 500));

      expect(tappedLatLng, isNotNull);
      expect(tappedLatLng!.latitude, closeTo(defaultCenter.latitude, 0.05));
      expect(tappedLatLng!.longitude, closeTo(defaultCenter.longitude, 0.05));
    });

    testWidgets('renders CircleLayer and PolylineLayer and respects interactive: false', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 400,
              child: AppInteractiveMap(
                forceWebDemoMode: true,
                initialCenter: defaultCenter,
                interactive: false,
                circles: {
                  const gmaps.Circle(
                    circleId: gmaps.CircleId('c1'),
                    center: defaultCenter,
                    radius: 500,
                  ),
                },
                polylines: {
                  const gmaps.Polyline(
                    polylineId: gmaps.PolylineId('l1'),
                    points: [
                      gmaps.LatLng(-6.9170, 107.6185),
                      gmaps.LatLng(-6.9180, 107.6195),
                    ],
                  ),
                },
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CircleLayer), findsOneWidget);
      expect(find.byType(PolylineLayer), findsOneWidget);
      final flutterMap = tester.widget<FlutterMap>(find.byType(FlutterMap));
      expect(flutterMap.options.interactionOptions.flags, InteractiveFlag.none);
    });

    testWidgets('delegates to GoogleMap when WebDemoConfig is disabled and forceWebDemoMode is false', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 400,
              child: AppInteractiveMap(
                googleMapKey: ValueKey('native_google_map'),
                initialCenter: defaultCenter,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(gmaps.GoogleMap), findsOneWidget);
      expect(find.byKey(const ValueKey('native_google_map')), findsOneWidget);
      expect(find.byType(FlutterMap), findsNothing);
    });

    testWidgets('markers have >= 48x48 tap target box and safe helpers do not throw before map ready', (tester) async {
      final unattachedController = MapController();
      expect(
        () => AppInteractiveMap.safeMove(unattachedController, defaultCenter, 16),
        returnsNormally,
      );
      expect(
        () => AppInteractiveMap.safeFitBounds(
          unattachedController,
          const [
            gmaps.LatLng(-6.917, 107.619),
            gmaps.LatLng(-6.918, 107.620),
          ],
        ),
        returnsNormally,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 400,
              child: AppInteractiveMap(
                forceWebDemoMode: true,
                initialCenter: defaultCenter,
                markers: {
                  gmaps.Marker(
                    markerId: const gmaps.MarkerId('pin'),
                    position: defaultCenter,
                    onTap: () {},
                  ),
                },
              ),
            ),
          ),
        ),
      );

      final markerLayer = tester.widget<MarkerLayer>(find.byType(MarkerLayer));
      expect(markerLayer.markers.single.width, greaterThanOrEqualTo(48));
      expect(markerLayer.markers.single.height, greaterThanOrEqualTo(48));
    });
  });
}
