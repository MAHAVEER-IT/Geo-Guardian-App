import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../config/app_config.dart';

/// Service for handling location permissions and GPS tracking
class LocationService {
  StreamSubscription<Position>? _positionStream;

  /// Check and request location permissions
  Future<bool> checkAndRequestPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('[ERROR] Location services are disabled');
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('[ERROR] Location permission denied');
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('[ERROR] Location permission denied forever');
      return false;
    }

    debugPrint('[INFO] Location permission granted');
    return true;
  }

  Future<Position?> getCurrentLocation() async {
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: AppConfig.gpsAccuracy,
      );
    } catch (e) {
      debugPrint('[ERROR] Failed to get current location: $e');
      return null;
    }
  }

  Stream<Position> startLocationStream() {
    final locationSettings = LocationSettings(
      accuracy: AppConfig.gpsAccuracy,
      distanceFilter: AppConfig.distanceFilter,
    );

    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }

  void stopLocationTracking() {
    _positionStream?.cancel();
    _positionStream = null;
    debugPrint('[INFO] Location tracking stopped');
  }

  void dispose() {
    stopLocationTracking();
  }
}
