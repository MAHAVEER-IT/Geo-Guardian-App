import 'package:maps_toolkit/maps_toolkit.dart';
import '../utils/location_utils.dart';

/// Represents a geofenced danger zone with polygon boundary
class DangerZone {
  final String id;
  final String name;
  final List<LatLng> polygon;

  DangerZone({required this.id, required this.name, required this.polygon});

  /// Creates DangerZone from API JSON (GeoJSON format)
  factory DangerZone.fromJson(Map<String, dynamic> json) {
    List<LatLng> polygon = [];

    if (json['geometry'] != null &&
        json['geometry']['type'] == 'Polygon' &&
        json['geometry']['coordinates'] != null) {
      final List<dynamic> coordinates = json['geometry']['coordinates'][0];

      // GeoJSON format: [longitude, latitude]
      for (var coord in coordinates) {
        polygon.add(LatLng(coord[1], coord[0]));
      }
    }

    return DangerZone(
      id: json['_id'] ?? '',
      name: json['name'] ?? 'Unknown Zone',
      polygon: polygon,
    );
  }

  bool containsLocation(double latitude, double longitude) {
    return PolygonUtil.containsLocation(
      LatLng(latitude, longitude),
      polygon,
      false,
    );
  }

  /// Returns distance to zone edge in meters (0 if inside)
  double distanceToZone(double latitude, double longitude) {
    if (containsLocation(latitude, longitude)) return 0;
    return LocationUtils.distanceToPolygon(latitude, longitude, polygon);
  }

  bool isNearZone(double latitude, double longitude, double warningDistance) {
    if (containsLocation(latitude, longitude)) return false;
    return distanceToZone(latitude, longitude) <= warningDistance;
  }
}
