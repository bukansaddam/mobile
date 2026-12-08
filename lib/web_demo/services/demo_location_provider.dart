import 'package:akar/features/linmas/jaga_tanah/presentation/models/jaga_tanah_reverse_geocoder.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Preset location entry for Web Demo location selection and reverse geocoding.
class DemoLocationPreset {
  final String label;
  final LatLng latLng;
  final JagaTanahAdminAddress address;

  const DemoLocationPreset({
    required this.label,
    required this.latLng,
    required this.address,
  });
}

/// Provides realistic Indonesian coordinates and instant reverse geocoding
/// for the interactive Web Demo without external network or platform calls.
class DemoLocationProvider {
  DemoLocationProvider._();

  /// Default demo coordinate (Gedung Sate, Bandung, Jawa Barat).
  static const LatLng defaultLatLng = LatLng(-6.9175, 107.6191);

  /// Default [Position] for Web Demo mode without triggering browser prompts.
  static Position get defaultPosition => Position(
    latitude: defaultLatLng.latitude,
    longitude: defaultLatLng.longitude,
    timestamp: DateTime.now(),
    accuracy: 5.0,
    altitude: 700.0,
    altitudeAccuracy: 5.0,
    heading: 0.0,
    headingAccuracy: 0.0,
    speed: 0.0,
    speedAccuracy: 0.0,
  );

  static const List<DemoLocationPreset> demoLocations = [
    DemoLocationPreset(
      label: 'Bandung — Gedung Sate',
      latLng: LatLng(-6.9175, 107.6191),
      address: (
        province: 'Jawa Barat',
        regency: 'Kota Bandung',
        district: 'Bandung Wetan',
        village: 'Citarum',
        landmarkAddress: 'Jl. Diponegoro No. 22, Citarum',
        postalCode: '40115',
      ),
    ),
    DemoLocationPreset(
      label: 'Bandung — Dago',
      latLng: LatLng(-6.8841, 107.6139),
      address: (
        province: 'Jawa Barat',
        regency: 'Kota Bandung',
        district: 'Coblong',
        village: 'Dago',
        landmarkAddress: 'Jl. Ir. H. Juanda No. 142, Dago',
        postalCode: '40135',
      ),
    ),
    DemoLocationPreset(
      label: 'Jakarta Pusat — Gambir',
      latLng: LatLng(-6.1754, 106.8272),
      address: (
        province: 'DKI Jakarta',
        regency: 'Kota Jakarta Pusat',
        district: 'Gambir',
        village: 'Gambir',
        landmarkAddress: 'Jl. Medan Merdeka Utara No. 10, Gambir',
        postalCode: '10110',
      ),
    ),
    DemoLocationPreset(
      label: 'Jakarta Selatan — Kebayoran Baru',
      latLng: LatLng(-6.2441, 106.7989),
      address: (
        province: 'DKI Jakarta',
        regency: 'Kota Jakarta Selatan',
        district: 'Kebayoran Baru',
        village: 'Melawai',
        landmarkAddress: 'Jl. Iskandarsyah Raya No. 65, Melawai',
        postalCode: '12160',
      ),
    ),
  ];

  /// Returns the closest Indonesian administrative address for [lat], [lng].
  static JagaTanahAdminAddress reverseGeocode(double lat, double lng) {
    var closest = demoLocations.first;
    var minDistSq = _distanceSq(lat, lng, closest.latLng);

    for (var i = 1; i < demoLocations.length; i++) {
      final candidate = demoLocations[i];
      final distSq = _distanceSq(lat, lng, candidate.latLng);
      if (distSq < minDistSq) {
        minDistSq = distSq;
        closest = candidate;
      }
    }
    return closest.address;
  }

  static double _distanceSq(double lat, double lng, LatLng target) {
    final dLat = lat - target.latitude;
    final dLng = lng - target.longitude;
    return dLat * dLat + dLng * dLng;
  }
}
