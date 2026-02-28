import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../config/app_config.dart';
import '../models/danger_zone.dart';
import '../models/safety_status.dart';
import '../services/alert_service.dart';
import '../services/location_service.dart';
import '../services/socket_service.dart';
import '../services/zone_service.dart';

/// Map view screen with GPS tracking and danger zone visualization
class MapViewScreen extends StatefulWidget {
  final List<DangerZone>? initialZones;
  final double? initialLat;
  final double? initialLng;

  const MapViewScreen({
    super.key,
    this.initialZones,
    this.initialLat,
    this.initialLng,
  });

  @override
  State<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends State<MapViewScreen> {
  // ==================== SERVICES ====================
  final LocationService _locationService = LocationService();
  final ZoneService _zoneService = ZoneService();
  final SocketService _socketService = SocketService();
  final AlertService _alertService = AlertService();

  // ==================== MAP CONTROLLER ====================
  final MapController _mapController = MapController();

  // ==================== STATE ====================
  LatLng? _currentPosition;
  SafetyStatus _safetyStatus = SafetyStatus.safe;
  String _statusMessage = 'Initializing...';
  List<DangerZone> _dangerZones = [];
  List<LatLng> _gpsTrack = []; // Store GPS path history
  bool _isFollowingUser = true;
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
    _mapController.dispose();
    super.dispose();
  }

  // ==================== INITIALIZATION ====================

  Future<void> _initialize() async {
    setState(() => _statusMessage = 'Checking permissions...');

    // Step 1: Check Location Permissions
    final hasPermission = await _locationService.checkAndRequestPermission();
    if (!hasPermission) {
      setState(() => _statusMessage = 'Location permission denied');
      return;
    }

    // Step 2: Use initial location if provided, otherwise get current
    if (widget.initialLat != null && widget.initialLng != null) {
      setState(() {
        _currentPosition = LatLng(widget.initialLat!, widget.initialLng!);
      });
      _mapController.move(_currentPosition!, AppConfig.defaultMapZoom);
    } else {
      final initialPosition = await _locationService.getCurrentLocation();
      if (initialPosition != null) {
        setState(() {
          _currentPosition = LatLng(
            initialPosition.latitude,
            initialPosition.longitude,
          );
        });
        _mapController.move(_currentPosition!, AppConfig.defaultMapZoom);
      }
    }

    // Step 3: Use provided zones or fetch them
    if (widget.initialZones != null && widget.initialZones!.isNotEmpty) {
      setState(() {
        _dangerZones = widget.initialZones!;
        _statusMessage =
            'Loaded ${_dangerZones.length} danger zones (from cache)';
      });
      debugPrint(
        '🗺️ MAP VIEW: Using ${_dangerZones.length} zones from main screen',
      );
    } else {
      await _fetchDangerZones();
    }

    // Step 4: Check initial safety status
    if (_currentPosition != null) {
      final status = _checkSafetyStatus(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
      );
      _handleStatusChange(
        status,
        _currentPosition!.latitude,
        _currentPosition!.longitude,
      );
    }

    // Step 5: Initialize Socket.IO
    _socketService.connect();

    // Step 6: Start GPS Tracking
    _startGPSTracking();
  }

  // ==================== FETCH ZONES ====================

  Future<void> _fetchDangerZones() async {
    try {
      setState(() => _statusMessage = 'Fetching danger zones...');
      _dangerZones = await _zoneService.fetchDangerZones();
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
    final newPosition = LatLng(position.latitude, position.longitude);

    setState(() {
      _currentPosition = newPosition;
      // Add to GPS track (limit to last 100 points)
      _gpsTrack.add(newPosition);
      if (_gpsTrack.length > AppConfig.maxGpsTrackPoints) {
        _gpsTrack.removeAt(0);
      }
    });

    // Move map to follow user if enabled
    if (_isFollowingUser) {
      _mapController.move(newPosition, _mapController.camera.zoom);
    }

    // Check safety status (danger, warning, or safe)
    final status = _checkSafetyStatus(position.latitude, position.longitude);

    _handleStatusChange(status, position.latitude, position.longitude);
  }

  // ==================== SAFETY STATUS CHECK ====================

  SafetyStatus _checkSafetyStatus(double latitude, double longitude) {
    debugPrint(
      '🗺️ MAP VIEW: Checking safety for Lat=$latitude, Lng=$longitude',
    );
    debugPrint('🗺️ MAP VIEW: Total zones loaded = ${_dangerZones.length}');

    bool isInsideZone = false;
    bool isNearZone = false;
    double minDistance = double.infinity;

    for (var zone in _dangerZones) {
      final contains = zone.containsLocation(latitude, longitude);
      debugPrint(
        '🗺️ MAP VIEW: Zone "${zone.name}" contains location = $contains',
      );

      if (contains) {
        isInsideZone = true;
        minDistance = 0;
        debugPrint('🚨 MAP VIEW: INSIDE ZONE "${zone.name}"');
        break;
      }

      final distance = zone.distanceToZone(latitude, longitude);
      debugPrint(
        '🗺️ MAP VIEW: Distance to "${zone.name}" = ${distance.toStringAsFixed(1)}m',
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

    setState(() {
      _nearestZoneDistance = minDistance == double.infinity
          ? null
          : minDistance;
    });

    final resultStatus = isInsideZone
        ? SafetyStatus.danger
        : isNearZone
        ? SafetyStatus.warning
        : SafetyStatus.safe;

    debugPrint('🗺️ MAP VIEW: Final status = $resultStatus');

    return resultStatus;
  }

  // ==================== STATUS CHANGE HANDLER ====================

  void _handleStatusChange(SafetyStatus newStatus, double lat, double lng) {
    final oldStatus = _safetyStatus;

    setState(() {
      _safetyStatus = newStatus;
      _statusMessage = newStatus.message;
    });

    if (newStatus == SafetyStatus.danger) {
      // Start continuous alert sound if transitioning to danger
      if (oldStatus != SafetyStatus.danger) {
        _alertService.startContinuousAlert(isDanger: true);
      }

      if (_alertService.shouldTriggerAlert()) {
        _alertService.triggerVibration();
        _socketService.sendDangerAlert(
          latitude: lat,
          longitude: lng,
          message: 'User entered danger zone!',
        );
        debugPrint('🚨 DANGER ALERT SENT: Lat=$lat, Lng=$lng');
      }
    } else if (newStatus == SafetyStatus.warning) {
      // Start continuous alert sound if transitioning to warning from safe
      if (oldStatus == SafetyStatus.safe) {
        _alertService.startContinuousAlert(isDanger: false);
      }

      if (oldStatus == SafetyStatus.safe &&
          _alertService.shouldTriggerAlert()) {
        _alertService.triggerWarningVibration();
        debugPrint('⚠️ WARNING: Approaching danger zone');
      }
    } else {
      // Stop continuous alert sound when transitioning to safe
      if (oldStatus != SafetyStatus.safe) {
        _alertService.stopContinuousAlert();
        _alertService.resetAlertState();
      }
    }
  }

  // ==================== BUILD MAP LAYERS ====================

  List<Polygon> _buildDangerZonePolygons() {
    return _dangerZones.map((zone) {
      return Polygon(
        points: zone.polygon
            .map((point) => LatLng(point.latitude, point.longitude))
            .toList(),
        color: Colors.red.withOpacity(0.3),
        borderColor: Colors.red,
        borderStrokeWidth: 2,
        isFilled: true,
      );
    }).toList();
  }

  List<Marker> _buildMarkers() {
    if (_currentPosition == null) return [];

    // Determine color and icon based on safety status
    Color markerColor;
    Color iconColor;
    String statusText;

    switch (_safetyStatus) {
      case SafetyStatus.danger:
        markerColor = Colors.red;
        iconColor = Colors.red;
        statusText = 'DANGER';
        break;
      case SafetyStatus.warning:
        markerColor = Colors.orange;
        iconColor = Colors.orange;
        statusText = 'WARNING';
        break;
      case SafetyStatus.safe:
        markerColor = Colors.green;
        iconColor = Colors.blue;
        statusText = 'SAFE';
        break;
    }

    return [
      Marker(
        point: _currentPosition!,
        width: 80,
        height: 80,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: markerColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                statusText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Icon(Icons.location_on, color: iconColor, size: 40),
          ],
        ),
      ),
    ];
  }

  Polyline _buildGPSTrack() {
    return Polyline(points: _gpsTrack, color: Colors.blue, strokeWidth: 3);
  }

  // ==================== UI BUILD ====================

  @override
  Widget build(BuildContext context) {
    // Determine app bar color based on safety status
    Color appBarColor;
    switch (_safetyStatus) {
      case SafetyStatus.danger:
        appBarColor = Colors.red;
        break;
      case SafetyStatus.warning:
        appBarColor = Colors.orange;
        break;
      case SafetyStatus.safe:
        appBarColor = Colors.green;
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Map View'),
        backgroundColor: appBarColor,
        actions: [
          IconButton(
            icon: Icon(
              _isFollowingUser ? Icons.my_location : Icons.location_searching,
            ),
            onPressed: () {
              setState(() => _isFollowingUser = !_isFollowingUser);
              if (_isFollowingUser && _currentPosition != null) {
                _mapController.move(
                  _currentPosition!,
                  _mapController.camera.zoom,
                );
              }
            },
            tooltip: _isFollowingUser ? 'Following GPS' : 'GPS Follow OFF',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchDangerZones,
            tooltip: 'Refresh Zones',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentPosition ?? const LatLng(0, 0),
              initialZoom: AppConfig.defaultMapZoom,
              minZoom: AppConfig.minMapZoom,
              maxZoom: AppConfig.maxMapZoom,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
              onPositionChanged: (position, hasGesture) {
                // Disable following when user manually moves map
                if (hasGesture) {
                  setState(() => _isFollowingUser = false);
                }
              },
            ),
            children: [
              // Tile Layer (OpenStreetMap)
              TileLayer(
                urlTemplate: AppConfig.mapTileUrl,
                userAgentPackageName: 'com.example.user',
                maxZoom: 19,
              ),

              // Danger Zone Polygons
              PolygonLayer(polygons: _buildDangerZonePolygons()),

              // GPS Track
              PolylineLayer(polylines: [_buildGPSTrack()]),

              // Current Location Marker
              MarkerLayer(markers: _buildMarkers()),
            ],
          ),

          // Status Bar at Top
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _getStatusColor(),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      _getStatusIcon(),
                      color: _getStatusColor(),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _statusMessage,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_safetyStatus == SafetyStatus.warning &&
                            _nearestZoneDistance != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              '${_nearestZoneDistance!.toStringAsFixed(1)}m away',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        if (_currentPosition != null)
                          Text(
                            'Lat: ${_currentPosition!.latitude.toStringAsFixed(6)}, '
                            'Lng: ${_currentPosition!.longitude.toStringAsFixed(6)}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontFamily: 'monospace',
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Info Panel at Bottom
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildInfoItem(
                    Icons.shield_outlined,
                    'Zones',
                    '${_dangerZones.length}',
                    Colors.grey.shade700,
                  ),
                  Container(width: 1, height: 40, color: Colors.grey.shade300),
                  _buildInfoItem(
                    Icons.timeline,
                    'Track',
                    '${_gpsTrack.length}',
                    Colors.grey.shade700,
                  ),
                  Container(width: 1, height: 40, color: Colors.grey.shade300),
                  _buildInfoItem(
                    Icons.cell_tower,
                    'Status',
                    _socketService.isConnected ? 'Live' : 'Offline',
                    _socketService.isConnected
                        ? const Color(0xFF4CAF50)
                        : Colors.grey.shade500,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor() {
    switch (_safetyStatus) {
      case SafetyStatus.safe:
        return const Color(0xFF4CAF50);
      case SafetyStatus.warning:
        return const Color(0xFFFF9800);
      case SafetyStatus.danger:
        return const Color(0xFFF44336);
    }
  }

  IconData _getStatusIcon() {
    switch (_safetyStatus) {
      case SafetyStatus.safe:
        return Icons.check_circle_outline;
      case SafetyStatus.warning:
        return Icons.error_outline;
      case SafetyStatus.danger:
        return Icons.cancel_outlined;
    }
  }
}
