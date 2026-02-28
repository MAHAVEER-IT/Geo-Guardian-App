import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../config/app_config.dart';
import '../models/danger_zone.dart';
import '../models/safety_status.dart';
import '../services/alert_service.dart';
import '../services/location_service.dart';
import '../services/socket_service.dart';
import '../services/zone_service.dart';
import '../widgets/location_display.dart';
import '../widgets/status_indicator.dart';
import '../widgets/status_message.dart';
import 'map_view_screen.dart';

/// Main screen for the Tourist Client app
class TouristClientScreen extends StatefulWidget {
  const TouristClientScreen({super.key});

  @override
  State<TouristClientScreen> createState() => _TouristClientScreenState();
}

class _TouristClientScreenState extends State<TouristClientScreen> {
  // ==================== SERVICES ====================
  final LocationService _locationService = LocationService();
  final ZoneService _zoneService = ZoneService();
  final SocketService _socketService = SocketService();
  final AlertService _alertService = AlertService();

  // ==================== STATE ====================
  SafetyStatus _safetyStatus = SafetyStatus.safe;
  double? _currentLat;
  double? _currentLng;
  String _statusMessage = 'Initializing...';
  List<DangerZone> _dangerZones = [];
  double? _nearestZoneDistance;

  // ==================== STREAMS ====================
  StreamSubscription<Position>? _positionStream;

  // ==================== LIFECYCLE ====================

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _locationService.dispose();
    _socketService.dispose();
    _alertService.dispose();
    super.dispose();
  }

  // ==================== INITIALIZATION ====================

  Future<void> _initialize() async {
    // Step 1: Check Location Permissions
    setState(() => _statusMessage = 'Checking permissions...');
    final hasPermission = await _locationService.checkAndRequestPermission();

    if (!hasPermission) {
      setState(() {
        _statusMessage = 'Location permission denied';
        _safetyStatus = SafetyStatus.danger;
      });
      return;
    }

    // Step 2: Fetch Danger Zones
    await _fetchDangerZones();

    // Step 3: Initialize Socket.IO
    _socketService.connect();

    // Step 4: Start GPS Tracking
    _startGPSTracking();
  }

  // ==================== FETCH ZONES ====================

  Future<void> _fetchDangerZones() async {
    try {
      setState(() => _statusMessage = 'Fetching danger zones...');

      // Try to get current position for nearby zones optimization
      try {
        final position = await _locationService.getCurrentLocation();
        if (position != null) {
          // GEOSPATIAL OPTIMIZATION: Fetch only nearby zones (5km radius)
          debugPrint('🚀 Using geospatial query for nearby zones');
          _dangerZones = await _zoneService.fetchNearbyZones(
            lat: position.latitude,
            lng: position.longitude,
            maxDistance: 5000, // 5km
            useCache: true,
          );
        } else {
          // Fallback to all zones
          _dangerZones = await _zoneService.fetchDangerZones();
        }
      } catch (e) {
        // If position not available, fetch all zones
        debugPrint('📍 Position not ready, fetching all zones');
        _dangerZones = await _zoneService.fetchDangerZones();
      }

      setState(() {
        _statusMessage = 'Loaded ${_dangerZones.length} danger zones';
      });
    } catch (e) {
      setState(() => _statusMessage = 'Error fetching zones: $e');
    }
  }

  // ==================== GPS TRACKING ====================

  void _startGPSTracking() {
    _positionStream = _locationService.startLocationStream().listen(
      (Position position) {
        _onLocationUpdate(position);
      },
      onError: (error) {
        debugPrint('❌ GPS Error: $error');
        setState(() => _statusMessage = 'GPS Error: $error');
      },
    );
  }

  // ==================== LOCATION UPDATE ====================

  void _onLocationUpdate(Position position) {
    setState(() {
      _currentLat = position.latitude;
      _currentLng = position.longitude;
    });

    // Check safety status (danger, warning, or safe)
    final status = _checkSafetyStatus(position.latitude, position.longitude);

    // Update UI and trigger alerts based on status
    _handleStatusChange(status, position.latitude, position.longitude);
  }

  // ==================== SAFETY STATUS CHECK ====================

  SafetyStatus _checkSafetyStatus(double latitude, double longitude) {
    debugPrint(
      '📱 MAIN SCREEN: Checking safety for Lat=$latitude, Lng=$longitude',
    );
    debugPrint('📱 MAIN SCREEN: Total zones loaded = ${_dangerZones.length}');

    bool isInsideZone = false;
    bool isNearZone = false;
    double minDistance = double.infinity;

    for (var zone in _dangerZones) {
      final contains = zone.containsLocation(latitude, longitude);
      debugPrint(
        '📱 MAIN SCREEN: Zone "${zone.name}" contains location = $contains',
      );

      // Check if inside the zone
      if (contains) {
        isInsideZone = true;
        minDistance = 0;
        debugPrint('🚨 MAIN SCREEN: INSIDE ZONE "${zone.name}"');
        break;
      }

      // Check proximity to zone
      final distance = zone.distanceToZone(latitude, longitude);
      debugPrint(
        '📱 MAIN SCREEN: Distance to "${zone.name}" = ${distance.toStringAsFixed(1)}m',
      );

      if (distance < minDistance) {
        minDistance = distance;
      }

      if (zone.isNearZone(
        latitude,
        longitude,
        AppConfig.proximityWarningDistance,
      )) {
        isNearZone = true;
      }
    }

    // Update nearest zone distance
    setState(() {
      _nearestZoneDistance = minDistance == double.infinity
          ? null
          : minDistance;
    });

    // Determine status
    final resultStatus = isInsideZone
        ? SafetyStatus.danger
        : isNearZone
        ? SafetyStatus.warning
        : SafetyStatus.safe;

    debugPrint('📱 MAIN SCREEN: Final status = $resultStatus');

    return resultStatus;
  }

  // ==================== STATUS CHANGE HANDLER ====================

  void _handleStatusChange(SafetyStatus newStatus, double lat, double lng) {
    final oldStatus = _safetyStatus;

    setState(() {
      _safetyStatus = newStatus;
      _statusMessage = newStatus.message;
    });

    // Handle status transitions
    if (newStatus == SafetyStatus.danger) {
      _handleDanger(lat, lng, oldStatus);
    } else if (newStatus == SafetyStatus.warning) {
      _handleWarning(lat, lng, oldStatus);
    } else {
      _handleSafe(oldStatus);
    }
  }

  // ==================== DANGER HANDLER ====================

  void _handleDanger(double lat, double lng, SafetyStatus oldStatus) {
    // Start continuous alert sound if transitioning to danger
    if (oldStatus != SafetyStatus.danger) {
      _alertService.startContinuousAlert(isDanger: true);
    }

    // Check if alert should be triggered (throttling)
    if (_alertService.shouldTriggerAlert()) {
      // Strong vibration for danger
      _alertService.triggerVibration();

      // Send Socket Event
      _socketService.sendDangerAlert(
        latitude: lat,
        longitude: lng,
        message: 'User entered danger zone!',
      );

      debugPrint('🚨 DANGER ALERT SENT: Lat=$lat, Lng=$lng');
    }
  }

  // ==================== WARNING HANDLER ====================

  void _handleWarning(double lat, double lng, SafetyStatus oldStatus) {
    // Start continuous alert sound if transitioning to warning from safe
    if (oldStatus == SafetyStatus.safe) {
      _alertService.startContinuousAlert(isDanger: false);
    }

    // Only alert when transitioning into warning (not repeatedly)
    if (oldStatus == SafetyStatus.safe && _alertService.shouldTriggerAlert()) {
      // Light vibration for warning
      _alertService.triggerWarningVibration();

      debugPrint('⚠️ WARNING: Approaching danger zone at $lat, $lng');
      debugPrint('   Distance: ${_nearestZoneDistance?.toStringAsFixed(1)}m');
    }
  }

  // ==================== SAFE HANDLER ====================

  void _handleSafe(SafetyStatus oldStatus) {
    // Stop continuous alert sound when transitioning to safe
    if (oldStatus != SafetyStatus.safe) {
      _alertService.stopContinuousAlert();
      _alertService.resetAlertState();
      debugPrint('✅ Back to safe zone - alert stopped');
    }
  }

  // ==================== UI BUILD ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Container(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Title
                  Text(
                    'GeoGuardian',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tourist Safety Monitor',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 48),

                  // Status Indicator
                  StatusIndicator(safetyStatus: _safetyStatus),

                  const SizedBox(height: 40),

                  // Status Message
                  StatusMessage(message: _statusMessage),

                  // Show distance to nearest zone if in warning status
                  if (_safetyStatus == SafetyStatus.warning &&
                      _nearestZoneDistance != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.social_distance,
                              color: Colors.grey.shade700,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${_nearestZoneDistance!.toStringAsFixed(1)}m away',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const Spacer(),

                  // Location Display
                  LocationDisplay(
                    latitude: _currentLat,
                    longitude: _currentLng,
                    zonesCount: _dangerZones.length,
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MapViewScreen(
                initialZones: _dangerZones,
                initialLat: _currentLat,
                initialLng: _currentLng,
              ),
            ),
          );
        },
        icon: Icon(Icons.map_outlined, size: 22, color: Colors.grey.shade700),
        label: Text(
          'View Map',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 2,
      ),
    );
  }
}
