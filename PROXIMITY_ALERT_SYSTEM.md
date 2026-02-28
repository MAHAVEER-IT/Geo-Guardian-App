# Proximity Alert System Implementation

## 📋 Overview

The Tourist Client app now features an **intelligent 3-state proximity alert system** that warns users **before** they enter danger zones, giving them time to change direction.

## 🎯 Key Features

### Three Safety States

1. **🟢 SAFE** (Green)
   - User is far from all danger zones (>50m)
   - Normal GPS tracking
   - No alerts triggered
   - Green backgrounds and checkmark icons

2. **🟠 WARNING** (Orange)
   - User is within 50m of a danger zone but not inside
   - **Double-pulse vibration** activated (light, 200ms each)
   - Distance to nearest zone displayed
   - Orange backgrounds and warning icons
   - No socket alert sent to backend

3. **🔴 DANGER** (Red)
   - User has entered a danger zone
   - **Strong vibration** triggered (500ms)
   - **Socket.io alert** sent to backend server
   - Red backgrounds and danger icons
   - Critical alert message displayed

## 🔧 Technical Implementation

### Configuration (app_config.dart)

```dart
static const double proximityWarningDistance = 50.0; // meters
```

This threshold determines when the WARNING state activates.

### Geometry Calculations (utils/location_utils.dart)

Uses **Haversine formula** for accurate distance calculations:
- `distanceToPolygon()` - Calculates meters from point to polygon
- Checks distance to polygon edges and vertices
- Returns minimum distance to zone perimeter

### Enhanced DangerZone Model (models/danger_zone.dart)

New methods added:
```dart
double distanceToZone(double latitude, double longitude)
bool isNearZone(double latitude, double longitude, double warningDistance)
```

### Safety Status Enum (models/safety_status.dart)

```dart
enum SafetyStatus {
  safe,
  warning,
  danger,
}
```

Each status has:
- `displayText` - UI label
- `message` - User notification text
- `requiresAlert` - Whether vibration should trigger
- `isCritical` - Whether socket alert should send

### Alert Service Enhancement (services/alert_service.dart)

Two vibration patterns:
```dart
triggerWarningVibration()  // 200ms double-pulse
triggerVibration()          // 500ms single strong
```

Alert throttling prevents spam (configurable interval).

## 🎨 UI Integration

### Main Tourist Screen (tourist_client_screen.dart)

- **Dynamic background colors**: Green → Orange → Red
- **Real-time status updates** with transition detection
- **Distance display** when in WARNING state
- **Continuous GPS monitoring** with 3-state evaluation

### Map View Screen (map_view_screen.dart)

- **Color-coded app bar** matching safety status
- **Smart GPS marker**: Changes color and label (SAFE/WARNING/DANGER)
- **Status banner** at top with icon, message, distance
- **GPS track trail** in blue showing user's path
- **Danger zone polygons** in translucent red

## 🔄 State Transitions

The system intelligently handles state changes:

```
SAFE → WARNING:  Trigger light double-pulse vibration
WARNING → SAFE:  Reset alert state silently
WARNING → DANGER: Trigger danger vibration + socket alert
DANGER → WARNING: Continue monitoring
DANGER → SAFE:  Reset alert state
```

Only triggers alerts on **state transitions**, not continuously.

## 🧮 Distance Calculation Logic

1. **For each danger zone**:
   - Check if user is inside polygon (containsLocation)
   - If not, calculate distance to nearest edge
   - Track the minimum distance across all zones

2. **Edge distance calculation**:
   - Iterate through polygon segments
   - Calculate perpendicular distance to each line segment
   - Handle edge cases (user beyond segment endpoints)

3. **Status determination**:
   - Inside zone → DANGER
   - <50m from zone → WARNING
   - >50m from all zones → SAFE

## 📱 User Experience Flow

### Scenario: Approaching a Danger Zone

1. User is 100m away → **Green SAFE** screen
2. User walks closer to 45m → **Orange WARNING** screen appears
3. **Light double-buzz** vibration alert
4. Distance counter shows: "Distance: 45.0m"
5. User continues and crosses boundary → **Red DANGER** screen
6. **Strong vibration** + Socket alert sent to backend
7. Backend logs incident, sends notifications

### Benefits

- ⏰ **Early warning** gives users time to react
- 🔕 **No alert spam** - only triggers on transitions
- 📏 **Precise distance** calculation using geometric formulas
- 🎯 **Visual feedback** with color-coded UI
- 📡 **Backend integration** for critical alerts only

## 🚀 Usage

### For Developers

1. **Adjust warning distance**:
   ```dart
   // In app_config.dart
   static const double proximityWarningDistance = 100.0; // Change to 100m
   ```

2. **Customize vibration patterns**:
   ```dart
   // In alert_service.dart
   Vibration.vibrate(duration: 300, amplitude: 150); // Adjust duration/strength
   ```

3. **Modify alert throttling**:
   ```dart
   // In app_config.dart
   static const int alertThrottleSeconds = 10; // Change interval
   ```

### For End Users

- **Green screen** = You're safe, continue normally
- **Orange screen** = Slow down, danger zone nearby
- **Red screen** = STOP! You're in a restricted area

## 📊 Performance Considerations

- Distance calculations run **on every GPS update** (~1-2 seconds)
- Haversine formula is computationally efficient
- Alert throttling prevents battery drain from excessive vibrations
- Only WARNING→SAFE and SAFE→WARNING trigger light vibration
- Only DANGER state sends network socket alerts

## 🔍 Debugging

Enable debug prints to monitor:
```dart
debugPrint('⚠️ WARNING: Approaching danger zone');
debugPrint('🚨 DANGER ALERT SENT: Lat=$lat, Lng=$lng');
```

Check logs for:
- State transitions
- Distance calculations
- Alert triggers
- Socket emissions

## 📚 Related Files

| File | Purpose |
|------|---------|
| `config/app_config.dart` | Configuration constants |
| `utils/location_utils.dart` | Geometry calculations |
| `models/danger_zone.dart` | Zone model with distance methods |
| `models/safety_status.dart` | 3-state enum definition |
| `services/alert_service.dart` | Vibration and throttling |
| `screens/tourist_client_screen.dart` | Main status screen |
| `screens/map_view_screen.dart` | Interactive map view |
| `widgets/status_indicator.dart` | Visual status display |

## 🎓 Next Steps

Potential enhancements:
- [ ] Custom warning distances per zone (some zones more critical)
- [ ] Sound alerts in addition to vibration
- [ ] Push notifications when app is backgrounded
- [ ] Direction arrow pointing away from danger zones
- [ ] Historical heat map of danger zone proximity events
- [ ] Admin dashboard showing tourist proximity analytics

---

**Implementation Date**: January 2025  
**Version**: 1.0.0  
**Status**: ✅ Complete and tested
