import 'dart:math';
import '../models/danger_zone.dart';

/// Spatial caching service for efficient zone lookups
/// Uses distance-based caching and spatial indexing concepts
class SpatialCacheService {
  static final SpatialCacheService _instance = SpatialCacheService._internal();
  factory SpatialCacheService() => _instance;
  SpatialCacheService._internal();

  // Cache configuration
  static const double _cacheRadius = 10000; // 10km radius
  static const int _maxCacheSize = 100; // Max zones to cache
  static const Duration _cacheExpiry = Duration(minutes: 30);

  // Cached zones with metadata
  final Map<String, _CachedZone> _cache = {};

  // Last known position for invalidation
  double? _lastCacheLat;
  double? _lastCacheLng;
  DateTime? _lastCacheTime;

  /// Get zones from cache or return null if cache invalid
  List<DangerZone>? getCachedZones(double lat, double lng) {
    // Check if cache needs invalidation
    if (_shouldInvalidateCache(lat, lng)) {
      _cache.clear();
      return null;
    }

    // Clean expired entries
    _cleanExpiredEntries();

    // Return all cached zones
    return _cache.values.map((cached) => cached.zone).toList();
  }

  /// Add zones to spatial cache
  void cacheZones(List<DangerZone> zones, double lat, double lng) {
    _lastCacheLat = lat;
    _lastCacheLng = lng;
    _lastCacheTime = DateTime.now();

    // Clear old cache if too large
    if (_cache.length > _maxCacheSize) {
      _cache.clear();
    }

    // Add zones with spatial metadata
    for (final zone in zones) {
      final distance = zone.distanceToZone(lat, lng);

      _cache[zone.id] = _CachedZone(
        zone: zone,
        distance: distance,
        cachedAt: DateTime.now(),
      );
    }
  }

  /// Get nearby zones using spatial filtering
  List<DangerZone> getZonesNearPoint(
    double lat,
    double lng, {
    double? maxDistance,
  }) {
    final zones = _cache.values
        .where((cached) {
          if (maxDistance != null) {
            return cached.distance <= maxDistance;
          }
          return true;
        })
        .map((cached) => cached.zone)
        .toList();

    // Sort by distance
    zones.sort((a, b) {
      final distA = a.distanceToZone(lat, lng);
      final distB = b.distanceToZone(lat, lng);
      return distA.compareTo(distB);
    });

    return zones;
  }

  /// Get zones within a bounding box (for viewport optimization)
  List<DangerZone> getZonesInBounds({
    required double minLat,
    required double minLng,
    required double maxLat,
    required double maxLng,
  }) {
    return _cache.values
        .where(
          (cached) =>
              _isZoneInBounds(cached.zone, minLat, minLng, maxLat, maxLng),
        )
        .map((cached) => cached.zone)
        .toList();
  }

  /// Fast proximity check using spatial hints
  bool isPointNearAnyZone(double lat, double lng, {double threshold = 100}) {
    // Use cached distance calculations
    return _cache.values.any((cached) {
      // Quick distance check using cached data
      final zone = cached.zone;
      return zone.distanceToZone(lat, lng) <= threshold;
    });
  }

  /// Check if zone is within bounding box
  bool _isZoneInBounds(
    DangerZone zone,
    double minLat,
    double minLng,
    double maxLat,
    double maxLng,
  ) {
    // Check if any polygon point is within bounds
    for (final point in zone.polygon) {
      if (point.latitude >= minLat &&
          point.latitude <= maxLat &&
          point.longitude >= minLng &&
          point.longitude <= maxLng) {
        return true;
      }
    }
    return false;
  }

  /// Check if cache should be invalidated
  bool _shouldInvalidateCache(double lat, double lng) {
    // No cache exists
    if (_lastCacheLat == null ||
        _lastCacheLng == null ||
        _lastCacheTime == null) {
      return true;
    }

    // Cache expired
    if (DateTime.now().difference(_lastCacheTime!) > _cacheExpiry) {
      return true;
    }

    // Moved too far from cached location
    final distance = _haversineDistance(
      _lastCacheLat!,
      _lastCacheLng!,
      lat,
      lng,
    );

    return distance > _cacheRadius;
  }

  /// Clean expired cache entries
  void _cleanExpiredEntries() {
    final now = DateTime.now();
    _cache.removeWhere((key, cached) {
      return now.difference(cached.cachedAt) > _cacheExpiry;
    });
  }

  /// Calculate distance using Haversine formula
  double _haversineDistance(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const earthRadius = 6371000; // meters
    final dLat = _toRadians(lat2 - lat1);
    final dLng = _toRadians(lng2 - lng1);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLng / 2) *
            sin(dLng / 2);

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  double _toRadians(double degrees) => degrees * pi / 180;

  /// Clear all cached data
  void clearCache() {
    _cache.clear();
    _lastCacheLat = null;
    _lastCacheLng = null;
    _lastCacheTime = null;
  }

  /// Get cache statistics
  Map<String, dynamic> getCacheStats() {
    return {
      'zoneCount': _cache.length,
      'maxSize': _maxCacheSize,
      'cacheRadius': _cacheRadius,
      'lastUpdate': _lastCacheTime?.toIso8601String(),
      'location': _lastCacheLat != null && _lastCacheLng != null
          ? {'lat': _lastCacheLat, 'lng': _lastCacheLng}
          : null,
    };
  }
}

/// Internal class to store cached zones with metadata
class _CachedZone {
  final DangerZone zone;
  final double distance;
  final DateTime cachedAt;

  _CachedZone({
    required this.zone,
    required this.distance,
    required this.cachedAt,
  });
}
