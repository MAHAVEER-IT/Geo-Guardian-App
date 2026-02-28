import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/danger_zone.dart';
import 'spatial_cache_service.dart';

/// Service for fetching danger zones from the backend API
/// Enhanced with geospatial indexing and caching
class ZoneService {
  final SpatialCacheService _cacheService = SpatialCacheService();

  Future<List<DangerZone>> fetchDangerZones() async {
    try {
      debugPrint('[INFO] Fetching danger zones from API...');

      final url = '${AppConfig.baseUrl}${AppConfig.zonesEndpoint}';
      final response = await http
          .get(Uri.parse(url), headers: {'Content-Type': 'application/json'})
          .timeout(AppConfig.apiTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List zonesData = data['zones'] ?? [];

        final zones = zonesData
            .map((zone) => DangerZone.fromJson(zone))
            .where((zone) => zone.polygon.isNotEmpty)
            .toList();

        debugPrint('[INFO] Successfully loaded ${zones.length} danger zones');
        return zones;
      } else {
        debugPrint('[ERROR] Failed to fetch zones: ${response.statusCode}');
        throw Exception('Failed to fetch zones: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('[ERROR] Error fetching zones: $e');
      throw Exception('Error fetching zones: $e');
    }
  }

  Future<List<DangerZone>> fetchNearbyZones({
    required double lat,
    required double lng,
    double maxDistance = 5000,
    bool useCache = true,
  }) async {
    try {
      if (useCache) {
        final cachedZones = _cacheService.getCachedZones(lat, lng);
        if (cachedZones != null && cachedZones.isNotEmpty) {
          debugPrint(
            '[CACHE] Using cached zones (${cachedZones.length} zones)',
          );
          return cachedZones;
        }
      }

      debugPrint(
        '[INFO] Fetching nearby zones from API (radius: ${maxDistance}m)...',
      );

      final url =
          '${AppConfig.baseUrl}/api/zones/nearby?lat=$lat&lng=$lng&maxDistance=$maxDistance';
      final response = await http
          .get(Uri.parse(url), headers: {'Content-Type': 'application/json'})
          .timeout(AppConfig.apiTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List zonesData = data['zones'] ?? [];

        final zones = zonesData
            .map((zone) => DangerZone.fromJson(zone))
            .where((zone) => zone.polygon.isNotEmpty)
            .toList();

        if (useCache) {
          _cacheService.cacheZones(zones, lat, lng);
        }

        debugPrint('[INFO] Loaded ${zones.length} nearby zones');
        return zones;
      } else {
        debugPrint(
          '[ERROR] Failed to fetch nearby zones: ${response.statusCode}',
        );
        throw Exception('Failed to fetch nearby zones: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('[ERROR] Error fetching nearby zones: $e');
      throw Exception('Error fetching nearby zones: $e');
    }
  }

  Future<Map<String, dynamic>> checkLocation({
    required double lat,
    required double lng,
  }) async {
    try {
      debugPrint('[INFO] Checking location: ($lat, $lng)');

      final url = '${AppConfig.baseUrl}/api/zones/check';
      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'lat': lat, 'lng': lng}),
          )
          .timeout(AppConfig.apiTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        debugPrint('[INFO] Location check: ${data['message']}');
        return data;
      } else {
        debugPrint('[ERROR] Failed to check location: ${response.statusCode}');
        throw Exception('Failed to check location: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('[ERROR] Error checking location: $e');
      throw Exception('Error checking location: $e');
    }
  }

  Future<List<DangerZone>> fetchZonesInBounds({
    required double minLat,
    required double minLng,
    required double maxLat,
    required double maxLng,
  }) async {
    try {
      debugPrint('[INFO] Fetching zones in bounds...');

      final url =
          '${AppConfig.baseUrl}/api/zones/within?minLat=$minLat&minLng=$minLng&maxLat=$maxLat&maxLng=$maxLng';
      final response = await http
          .get(Uri.parse(url), headers: {'Content-Type': 'application/json'})
          .timeout(AppConfig.apiTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List zonesData = data['zones'] ?? [];

        final zones = zonesData
            .map((zone) => DangerZone.fromJson(zone))
            .where((zone) => zone.polygon.isNotEmpty)
            .toList();

        debugPrint('[INFO] Loaded ${zones.length} zones in viewport');
        return zones;
      } else {
        debugPrint(
          '[ERROR] Failed to fetch zones in bounds: ${response.statusCode}',
        );
        throw Exception(
          'Failed to fetch zones in bounds: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('[ERROR] Error fetching zones in bounds: $e');
      throw Exception('Error fetching zones in bounds: $e');
    }
  }

  Future<List<DangerZone>> refreshZones() async {
    return fetchDangerZones();
  }

  Map<String, dynamic> getCacheStats() {
    return _cacheService.getCacheStats();
  }

  void clearCache() {
    _cacheService.clearCache();
  }
}
