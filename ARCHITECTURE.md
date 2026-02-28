# Project Structure - Geo-Guardian Tourist Client

## 📁 File Organization

The codebase has been organized following Flutter best practices with clear separation of concerns:

```
lib/
├── main.dart                           # App entry point
├── config/
│   └── app_config.dart                # Configuration constants
├── models/
│   └── danger_zone.dart               # Data models
├── services/
│   ├── location_service.dart          # GPS & location permissions
│   ├── zone_service.dart              # API calls for danger zones
│   ├── socket_service.dart            # Socket.IO communication
│   └── alert_service.dart             # Vibration & alert logic
├── screens/
│   └── tourist_client_screen.dart     # Main screen UI & logic
└── widgets/
    ├── status_indicator.dart          # Circular status widget
    ├── location_display.dart          # Location info widget
    └── status_message.dart            # Status message widget
```

---

## 📄 File Descriptions

### **Entry Point**

#### `main.dart` (23 lines)
- Minimal entry point
- Contains only `main()` and `GeoGuardianApp` widget
- Configures MaterialApp theme and routing

---

### **Configuration Layer**

#### `config/app_config.dart`
**Purpose:** Centralized configuration management

**Contents:**
- Backend URL (API & Socket.IO)
- GPS settings (accuracy, distance filter)
- Alert settings (throttle time, vibration duration)
- API timeout constants

**Why Separate:** Easy to switch between dev/prod environments, adjust settings without touching business logic

---

### **Data Models**

#### `models/danger_zone.dart`
**Purpose:** Data structure for danger zones

**Key Features:**
- `fromJson()` factory for API parsing
- `containsLocation()` method for point-in-polygon checks
- Encapsulates GeoJSON polygon data

**Why Separate:** Type safety, reusability, clean data layer

---

### **Service Layer**

#### `services/location_service.dart`
**Purpose:** Location permissions & GPS tracking

**Responsibilities:**
- Check and request location permissions
- Get current location
- Stream location updates
- Handle GPS errors

**Public Methods:**
```dart
Future<bool> checkAndRequestPermission()
Future<Position?> getCurrentLocation()
Stream<Position> startLocationStream()
void stopLocationTracking()
void dispose()
```

---

#### `services/zone_service.dart`
**Purpose:** API communication for danger zones

**Responsibilities:**
- Fetch danger zones from backend
- Parse GeoJSON response
- Handle API errors

**Public Methods:**
```dart
Future<List<DangerZone>> fetchDangerZones()
Future<List<DangerZone>> refreshZones()
```

---

#### `services/socket_service.dart`
**Purpose:** Real-time Socket.IO communication

**Responsibilities:**
- Connect/disconnect from server
- Send danger alerts
- Listen to custom events
- Handle connection errors

**Public Methods:**
```dart
void connect()
void sendDangerAlert({required double latitude, required double longitude, String? message})
void on(String event, Function(dynamic) callback)
void disconnect()
void dispose()
```

---

#### `services/alert_service.dart`
**Purpose:** Alert management & throttling

**Responsibilities:**
- Trigger vibration
- Throttle alert frequency
- Track alert state
- Reset when exiting danger zone

**Public Methods:**
```dart
Future<void> triggerVibration()
bool shouldTriggerAlert()
void resetAlertState()
int? getSecondsSinceLastAlert()
```

---

### **Presentation Layer**

#### `screens/tourist_client_screen.dart`
**Purpose:** Main UI screen & orchestration

**Responsibilities:**
- Initialize all services
- Coordinate GPS tracking with danger detection
- Manage UI state
- Handle lifecycle events

**Key Features:**
- Uses all service classes
- Manages location stream subscription
- Orchestrates danger detection flow
- Builds responsive UI

---

### **UI Components**

#### `widgets/status_indicator.dart`
**Purpose:** Large circular status display

**Props:**
- `isSafe` (bool) - Determines icon & text

**Visual:**
- Green checkmark when safe
- Red warning when in danger
- Animated, large circular container

---

#### `widgets/location_display.dart`
**Purpose:** Shows current GPS coordinates

**Props:**
- `latitude` (double?) - Current latitude
- `longitude` (double?) - Current longitude
- `zonesCount` (int) - Number of loaded zones

**Features:**
- Formatted coordinate display
- "Waiting for GPS..." placeholder
- Zone count indicator

---

#### `widgets/status_message.dart`
**Purpose:** Displays status text

**Props:**
- `message` (String) - Status message to display

**Simple:** Just styled text for status updates

---

## 🔄 Data Flow

```
┌─────────────────────────────────────────────────────┐
│              TouristClientScreen                    │
│  (Orchestrates everything)                          │
└─────────────────────────────────────────────────────┘
          │                │                │
          ▼                ▼                ▼
┌─────────────────┐  ┌─────────────┐  ┌─────────────┐
│ LocationService │  │ ZoneService │  │SocketService│
│ (GPS Tracking)  │  │ (API Calls) │  │ (Real-time) │
└─────────────────┘  └─────────────┘  └─────────────┘
          │                │                │
          └────────────────┼────────────────┘
                           ▼
                   ┌───────────────┐
                   │ AlertService  │
                   │ (Vibration)   │
                   └───────────────┘
                           │
                           ▼
                     ┌──────────┐
                     │   User   │
                     └──────────┘
```

---

## 🎯 Benefits of This Structure

### **1. Separation of Concerns**
- Each file has a single, clear responsibility
- Easy to understand what each component does
- No mixing of UI, business logic, and data layers

### **2. Testability**
- Services can be unit tested independently
- UI widgets can be tested in isolation
- Mock services easily for testing screens

### **3. Maintainability**
- Changes to GPS logic? Edit `location_service.dart`
- API endpoint changed? Edit `app_config.dart`
- UI update? Modify widgets without touching services

### **4. Reusability**
- Services can be used in other screens
- Widgets can be reused throughout the app
- Models ensure consistent data structures

### **5. Scalability**
- Easy to add new services (e.g., notification_service)
- Simple to create additional screens
- Clear where to add new features

### **6. Code Navigation**
- Instantly find what you're looking for
- No scrolling through 500-line files
- IDE autocomplete works better

---

## 🛠️ How to Modify

### **Change Backend URL:**
1. Edit `config/app_config.dart`
2. Update `baseUrl` constant
3. That's it! All services use this config

### **Add New Service:**
1. Create `services/my_service.dart`
2. Import in screen: `import '../services/my_service.dart';`
3. Instantiate in screen state: `final MyService _myService = MyService();`

### **Create New Widget:**
1. Create `widgets/my_widget.dart`
2. Define props in constructor
3. Import and use in screen

### **Adjust GPS Settings:**
1. Edit `config/app_config.dart`
2. Change `gpsAccuracy` or `distanceFilter`

### **Modify Alert Behavior:**
1. Edit `services/alert_service.dart`
2. Change throttling logic, vibration patterns, etc.

---

## 📊 File Size Comparison

| Before (1 file) | After (organized) |
|----------------|-------------------|
| main.dart: 477 lines | main.dart: 23 lines |
| | + 10 other focused files |
| | Average: ~50 lines each |

**Result:** Much more maintainable and readable!

---

## 🚀 Quick Reference

### **Need to...**

| Task | File to Edit |
|------|--------------|
| Change API endpoint | `config/app_config.dart` |
| Modify GPS accuracy | `config/app_config.dart` |
| Add new danger zone method | `models/danger_zone.dart` |
| Fix location permission issue | `services/location_service.dart` |
| Debug API calls | `services/zone_service.dart` |
| Change socket event name | `services/socket_service.dart` |
| Adjust vibration pattern | `services/alert_service.dart` |
| Modify main UI layout | `screens/tourist_client_screen.dart` |
| Style status indicator | `widgets/status_indicator.dart` |
| Change coordinate display | `widgets/location_display.dart` |

---

## ✅ Best Practices Used

1. ✅ **Single Responsibility Principle** - Each file does one thing
2. ✅ **Dependency Injection** - Services injected into screen
3. ✅ **Configuration Management** - Centralized constants
4. ✅ **Clean Architecture** - Clear layers (data/domain/presentation)
5. ✅ **DRY (Don't Repeat Yourself)** - Reusable widgets & services
6. ✅ **Documentation** - Clear comments and summaries
7. ✅ **Error Handling** - Try-catch in all services
8. ✅ **Resource Management** - Proper dispose() methods

---

## 🎓 Learning Resources

To understand this architecture better:
- [Flutter Clean Architecture](https://resocoder.com/flutter-clean-architecture-tdd/)
- [Flutter App Architecture](https://codewithandrea.com/articles/flutter-app-architecture-riverpod-introduction/)
- [Separation of Concerns](https://en.wikipedia.org/wiki/Separation_of_concerns)

---

**Built with ❤️ following Flutter best practices**
