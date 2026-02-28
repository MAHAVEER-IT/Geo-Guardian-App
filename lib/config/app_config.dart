import 'package:geolocator/geolocator.dart';

/// Application-wide configuration constants
class AppConfig {
  // Backend server URL
  // For development: Use 'http://10.0.2.2:5000' (Android Emulator) or 'http://YOUR_IP:5000' (Physical Device)
  static const String baseUrl = 'https://geo-guardian-backend.onrender.com';
  static const String zonesEndpoint = '/api/zones';
  static const String dangerAlertEvent = 'mobile_danger_alert';

  // GPS settings
  static const LocationAccuracy gpsAccuracy = LocationAccuracy.high;
  static const int distanceFilter = 10; // meters

  // Alert settings
  static const double proximityWarningDistance = 50.0; // meters
  static const int alertThrottleSeconds = 30;
  static const int vibrationDuration = 500; // milliseconds

  // API configuration
  static const Duration apiTimeout = Duration(seconds: 10);

  // Map settings
  static const double defaultMapZoom = 15.0;
  static const double minMapZoom = 5.0;
  static const double maxMapZoom = 18.0;
  static const int maxGpsTrackPoints = 100;
  static const String mapTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
}
