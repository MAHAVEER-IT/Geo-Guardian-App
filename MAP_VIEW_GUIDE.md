# Map View Feature - Documentation

## 🗺️ Overview

The Map View feature provides a real-time, interactive Leaflet-based map with GPS tracking, danger zone visualization, and path history for the Geo-Guardian Tourist Client app.

---

## ✨ Features

### 1. **Interactive Map**
- ✅ OpenStreetMap tiles (Leaflet-based)
- ✅ Pan and zoom controls
- ✅ Gesture-based navigation
- ✅ Smooth animations

### 2. **GPS Tracking**
- ✅ Real-time location marker
- ✅ Automatic map following (toggleable)
- ✅ Blue path trail showing movement history
- ✅ Stores last 100 GPS points

### 3. **Danger Zone Visualization**
- ✅ Red semi-transparent polygons
- ✅ Clear zone boundaries
- ✅ Real-time danger detection
- ✅ Visual alerts on map

### 4. **Status Indicators**
- ✅ Live status bar (Safe/Danger)
- ✅ Current coordinates display
- ✅ Zone count
- ✅ GPS track points count
- ✅ Socket connection status

---

## 🚀 Usage

### **Opening Map View**

From the main screen, tap the **"Map View"** floating action button at the bottom right.

### **Map Controls**

| Control | Function |
|---------|----------|
| 📍 My Location Button | Toggle GPS following ON/OFF |
| 🔄 Refresh Button | Reload danger zones from server |
| ← Back Arrow | Return to main status screen |
| Pinch/Zoom | Zoom in/out |
| Pan | Move map around |

### **Visual Elements**

#### **User Marker**
- **Blue pin** with status label (SAFE/DANGER)
- Updates in real-time with GPS

#### **GPS Track**
- **Blue line** showing your path
- Last 100 location points
- Clears when app restarts

#### **Danger Zones**
- **Red polygons** with semi-transparent fill
- **Red borders** marking boundaries
- Multiple zones displayed simultaneously

#### **Status Bar (Top)**
- **Green background** = Safe
- **Red background** = Inside danger zone
- Shows current lat/lng coordinates
- Displays active status message

#### **Info Panel (Bottom)**
- **Zones**: Number of danger zones loaded
- **Track Points**: GPS history count
- **Socket**: Connection status (Connected/Offline)

---

## 🛠️ Technical Details

### **Dependencies Used**

```yaml
flutter_map: ^7.0.2        # Leaflet-based mapping
latlong2: ^0.9.1           # Lat/Lng calculations
```

### **Map Configuration**

Located in [config/app_config.dart](../lib/config/app_config.dart):

```dart
// Default map zoom level
static const double defaultMapZoom = 15.0;

// Minimum map zoom level
static const double minMapZoom = 5.0;

// Maximum map zoom level
static const double maxMapZoom = 18.0;

// Maximum GPS track points to store
static const int maxGpsTrackPoints = 100;

// OpenStreetMap tile URL template
static const String mapTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
```

### **File Structure**

```
lib/
├── screens/
│   ├── tourist_client_screen.dart   # Main screen with map button
│   └── map_view_screen.dart         # Map view implementation
├── config/
│   └── app_config.dart              # Map settings
└── services/                        # Location, Zone, Socket services
```

---

## 🎨 UI Behavior

### **GPS Following Mode**

**ON (Default):**
- Map automatically centers on your location
- Icon: 📍 (blue filled)
- Follows as you move

**OFF:**
- Map stays where you positioned it
- Icon: 🔍 (outline only)
- Manual pan/zoom control

**Auto-Disable:**
- Automatically turns OFF when you manually pan the map
- Prevents fighting between user input and auto-centering

### **Color Coding**

| Element | Safe | Danger |
|---------|------|--------|
| Status Bar | Green | Red |
| Location Label | "SAFE" (green) | "DANGER" (red) |
| Location Pin | Blue | Red |
| AppBar | Green | Red |

---

## 📊 Data Flow

```
GPS Update
    ↓
Update Current Position
    ↓
Add to GPS Track (max 100 points)
    ↓
Check Point-in-Polygon
    ↓
Update Map Marker & UI
    ↓
If Following: Move Map to Position
    ↓
If Danger: Trigger Alerts
```

---

## 🔧 Customization

### **Change Default Zoom**

Edit [app_config.dart](../lib/config/app_config.dart):
```dart
static const double defaultMapZoom = 15.0; // Change this value
```

### **Change Track History Length**

Edit [app_config.dart](../lib/config/app_config.dart):
```dart
static const int maxGpsTrackPoints = 100; // Store more/less points
```

### **Change Map Tile Provider**

Edit [app_config.dart](../lib/config/app_config.dart):
```dart
// Example: Use CartoDB tiles
static const String mapTileUrl = 
  'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png';
```

**Popular Tile Providers:**
- OpenStreetMap: `https://tile.openstreetmap.org/{z}/{x}/{y}.png`
- CartoDB Light: `https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png`
- CartoDB Dark: `https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png`

### **Customize Danger Zone Colors**

Edit [map_view_screen.dart](../lib/screens/map_view_screen.dart#L206):
```dart
Polygon(
  points: zone.polygon,
  color: Colors.red.withOpacity(0.3),  // Fill color
  borderColor: Colors.red,              // Border color
  borderStrokeWidth: 2,                 // Border width
  isFilled: true,
)
```

### **Customize GPS Track**

Edit [map_view_screen.dart](../lib/screens/map_view_screen.dart#L252):
```dart
Polyline(
  points: _gpsTrack,
  color: Colors.blue,      // Track color
  strokeWidth: 3,          // Track thickness
)
```

---

## 🐛 Troubleshooting

### **Map Not Loading**

**Symptoms:** Gray tiles or no map visible

**Solutions:**
1. Check internet connection
2. Verify OpenStreetMap is accessible
3. Try alternative tile provider
4. Check device date/time settings

### **GPS Not Updating on Map**

**Symptoms:** Blue marker not moving

**Solutions:**
1. Check location permissions are granted
2. Enable high-accuracy GPS in phone settings
3. Go outdoors for better GPS signal
4. Check console for GPS errors

### **Map Not Following GPS**

**Symptoms:** Map stays in one position

**Solutions:**
1. Check if GPS Following is ON (📍 icon should be filled)
2. Tap the My Location button to re-enable
3. Manually pan to your location
4. Restart the app if stuck

### **Danger Zones Not Showing**

**Symptoms:** No red polygons on map

**Solutions:**
1. Check backend server is running
2. Verify zones exist in database
3. Tap refresh button (🔄) to reload zones
4. Check network connectivity
5. Review console logs for API errors

### **GPS Track Line Missing**

**Symptoms:** No blue line showing path

**Solutions:**
1. Move at least 10 meters (GPS track requires movement)
2. Check if track points > 1 in info panel
3. Ensure GPS is actively tracking
4. Blue line appears after 2+ GPS updates

---

## 📱 Performance Tips

### **Optimize for Battery**

1. **Reduce GPS Accuracy** (in [app_config.dart](../lib/config/app_config.dart)):
   ```dart
   static const LocationAccuracy gpsAccuracy = LocationAccuracy.balanced;
   ```

2. **Increase Distance Filter**:
   ```dart
   static const int distanceFilter = 20; // Update every 20m instead of 10m
   ```

3. **Reduce Track Points**:
   ```dart
   static const int maxGpsTrackPoints = 50; // Store fewer points
   ```

### **Improve Map Performance**

1. **Simplify Danger Zones**: Reduce polygon complexity in admin panel
2. **Limit Zoom Range**: Narrower min/max zoom reduces tile loading
3. **Cache Tiles**: Consider using `flutter_map` tile caching plugins

---

## 🌐 Network Requirements

- **Tile Loading**: Requires internet for map tiles
- **Danger Zones**: Requires backend connection for zone data
- **Socket.IO**: Optional for real-time alerts (works offline for local tracking)

**Offline Capability:**
- GPS tracking works offline
- Previously loaded zones work offline
- Alerts trigger offline (vibration only, no socket emit)
- Map tiles won't load without internet

---

## 🎯 Use Cases

### **Tourist Safety**
- Real-time tracking in restricted areas
- Visual warning when approaching danger zones
- Path history for navigation review

### **Field Work**
- Monitor team member locations
- Define work zones vs. restricted zones
- Record movement patterns

### **Emergency Response**
- Quick visual assessment of danger zone proximity
- Historical path for incident reconstruction
- Real-time location sharing via socket

---

## 📚 API Reference

### **MapViewScreen**

**Location:** [screens/map_view_screen.dart](../lib/screens/map_view_screen.dart)

**Key Methods:**

```dart
// Initialize map and services
Future<void> _initialize()

// Start GPS tracking
void _startGPSTracking()

// Handle location updates
void _onLocationUpdate(Position position)

// Check if inside danger zone
bool _isInsideDangerZone(double latitude, double longitude)

// Build map layers
List<Polygon> _buildDangerZonePolygons()
List<Marker> _buildMarkers()
Polyline _buildGPSTrack()
```

**State Variables:**

```dart
LatLng? _currentPosition           // Current GPS location
bool _isSafe                       // Safety status
List<DangerZone> _dangerZones      // Loaded danger zones
List<LatLng> _gpsTrack             // GPS path history
bool _isFollowingUser              // GPS following toggle
```

---

## 🔐 Permissions

Map view requires the same permissions as the main app:

- ✅ `ACCESS_FINE_LOCATION` - Precise GPS
- ✅ `ACCESS_COARSE_LOCATION` - Approximate location
- ✅ `INTERNET` - Map tile loading

**Already configured in AndroidManifest.xml**

---

## 🚦 Status Indicators Explained

### **Top Status Bar**

| Icon | Color | Meaning |
|------|-------|---------|
| ✅ Check Circle | Green | Currently safe |
| ⚠️ Warning | Red | Inside danger zone |

### **Bottom Info Panel**

| Metric | Icon | Description |
|--------|------|-------------|
| Zones | 🚨 | Number of danger zones loaded from server |
| Track Points | 🛤️ | Number of GPS points in history (max 100) |
| Socket | 📡 | Backend connection status |

---

## 💡 Pro Tips

1. **Battery Saving**: Disable GPS following when just viewing static zones
2. **Better Accuracy**: Wait 30 seconds after app start for GPS to stabilize
3. **Clear Track**: Restart app to clear GPS trail
4. **Custom Zones**: Use admin panel to add zones before field use
5. **Offline Planning**: Pre-load zones while connected, then work offline

---

## 🔄 Updates & Refresh

### **Auto-Refresh**
- GPS location: Every 10 meters (configurable)
- Map position: Real-time when following
- Danger detection: Real-time on GPS update

### **Manual Refresh**
- Tap 🔄 button to reload danger zones
- Pull to refresh not implemented (tap button instead)

---

## 📖 Related Documentation

- [Main App Setup Guide](../SETUP_GUIDE.md)
- [Architecture Guide](../ARCHITECTURE.md)
- [Service Layer Documentation](../ARCHITECTURE.md#service-layer)
- [Configuration Options](../ARCHITECTURE.md#config-layer)

---

## 🎓 Learning Resources

- [Flutter Map Documentation](https://docs.fleaflet.dev/)
- [OpenStreetMap Tile Usage](https://operations.osmfoundation.org/policies/tiles/)
- [Leaflet.js Docs](https://leafletjs.com/) (Conceptual reference)
- [LatLng2 Package](https://pub.dev/packages/latlong2)

---

**Built with 🗺️ using Flutter Map (Leaflet)**

---

## Version History

- **v1.0.0** - Initial map view implementation
  - OpenStreetMap integration
  - GPS tracking with path history
  - Danger zone polygon visualization
  - Real-time safety status
  - Configurable map settings
