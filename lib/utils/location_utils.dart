import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:maps_toolkit/maps_toolkit.dart' as maps_toolkit;

/// Utility class for location and geometry calculations
class LocationUtils {
  /// Calculate the minimum distance from a point to a polygon in meters
  /// Returns the shortest distance to any edge of the polygon
  static double distanceToPolygon(
    double latitude,
    double longitude,
    List<maps_toolkit.LatLng> polygon,
  ) {
    if (polygon.isEmpty) return double.infinity;

    final point = maps_toolkit.LatLng(latitude, longitude);
    double minDistance = double.infinity;

    // Check distance to each edge of the polygon
    for (int i = 0; i < polygon.length; i++) {
      final start = polygon[i];
      final end = polygon[(i + 1) % polygon.length];

      // Calculate distance to this edge
      final distance = _distanceToLineSegment(point, start, end);
      if (distance < minDistance) {
        minDistance = distance;
      }
    }

    return minDistance;
  }

  /// Calculate distance from a point to a line segment
  static double _distanceToLineSegment(
    maps_toolkit.LatLng point,
    maps_toolkit.LatLng lineStart,
    maps_toolkit.LatLng lineEnd,
  ) {
    // If the line is actually a point, return distance to that point
    if (lineStart.latitude == lineEnd.latitude &&
        lineStart.longitude == lineEnd.longitude) {
      return _haversineDistance(
        point.latitude,
        point.longitude,
        lineStart.latitude,
        lineStart.longitude,
      );
    }

    // Calculate the projection of the point onto the line
    final x = point.longitude;
    final y = point.latitude;
    final x1 = lineStart.longitude;
    final y1 = lineStart.latitude;
    final x2 = lineEnd.longitude;
    final y2 = lineEnd.latitude;

    final A = x - x1;
    final B = y - y1;
    final C = x2 - x1;
    final D = y2 - y1;

    final dot = A * C + B * D;
    final lenSq = C * C + D * D;
    double param = -1;

    if (lenSq != 0) {
      param = dot / lenSq;
    }

    double xx, yy;

    if (param < 0) {
      xx = x1;
      yy = y1;
    } else if (param > 1) {
      xx = x2;
      yy = y2;
    } else {
      xx = x1 + param * C;
      yy = y1 + param * D;
    }

    return _haversineDistance(point.latitude, point.longitude, yy, xx);
  }

  /// Calculate distance between two points using Haversine formula
  /// Returns distance in meters
  static double _haversineDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371000; // Earth radius in meters

    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  /// Convert degrees to radians
  static double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  /// Calculate distance between two lat/lng points using Geolocator
  /// Returns distance in meters
  static double distanceBetween(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }
}
