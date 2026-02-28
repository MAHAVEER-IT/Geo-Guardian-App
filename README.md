# 🌍 Geo-Guardian Tourist Client

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.8.1-02569B?style=for-the-badge&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?style=for-the-badge&logo=dart)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

**A real-time geospatial safety application for tourists**

[Features](#-features) • [Installation](#-installation) • [Documentation](#-documentation) • [Related Projects](#-related-projects)

</div>

---

## 📖 Overview

**Geo-Guardian Tourist Client** is a Flutter-based mobile application that provides real-time safety alerts to tourists when they approach or enter dangerous zones. Using advanced geospatial indexing, GPS tracking, and Socket.IO communication, the app ensures tourists stay informed about their surroundings.

### Key Highlights

✨ **Real-time Proximity Alerts** - Get notified when approaching danger zones  
🗺️ **Interactive Map Visualization** - View danger zones on an OpenStreetMap interface  
📡 **Live Socket.IO Integration** - Instant communication with backend servers  
🎯 **High-Precision GPS Tracking** - Accurate location monitoring  
🔔 **Vibration & Audio Alerts** - Multi-sensory warning system  
⚡ **Spatial Caching** - Optimized performance with intelligent zone caching  

---

## 🚀 Features

### Core Functionality

- **🌐 Geospatial Safety Monitoring**
  - Real-time location tracking with configurable accuracy
  - Polygon-based danger zone detection
  - Distance calculation from nearest danger zone
  
- **⚠️ Smart Alert System**
  - Proximity warnings (50m threshold)
  - Continuous audio alerts with looping sounds
  - Vibration patterns for danger and warning states
  - Alert throttling to prevent notification spam

- **🗺️ Interactive Map Features**
  - OpenStreetMap integration
  - Visual danger zone overlays
  - GPS track history (up to 100 points)
  - User location marker with heading indicator
  - Live map updates

- **📊 Status Dashboard**
  - Real-time safety status (Safe/Warning/Danger)
  - Current coordinates display
  - Distance to nearest zone
  - Visual status indicators

- **💾 Performance Optimization**
  - Spatial caching service (10km radius)
  - Distance-based zone filtering
  - Bounding box viewport optimization
  - Cache expiry management (30-minute TTL)

---

## 🛠️ Tech Stack

### Frontend Framework
- **Flutter** (3.8.1+) - Cross-platform mobile framework
- **Dart** (3.0+) - Programming language

### Key Dependencies

| Package | Purpose |
|---------|---------|
| `geolocator` | GPS location tracking |
| `flutter_map` | Map visualization |
| `latlong2` | Geographical calculations |
| `socket_io_client` | Real-time communication |
| `http` | REST API requests |
| `audioplayers` | Alert sound playback |
| `vibration` | Haptic feedback |

---

## 🏗️ Architecture

### Project Structure

```
lib/
├── main.dart                      # Application entry point
├── config/
│   └── app_config.dart           # Global configuration
├── models/
│   ├── danger_zone.dart          # Zone data model
│   └── safety_status.dart        # Safety state enum
├── screens/
│   ├── tourist_client_screen.dart # Main dashboard
│   └── map_view_screen.dart      # Interactive map view
├── services/
│   ├── location_service.dart     # GPS & permissions
│   ├── zone_service.dart         # API communication
│   ├── socket_service.dart       # WebSocket handling
│   ├── alert_service.dart        # Alert management
│   └── spatial_cache_service.dart # Caching logic
├── utils/
│   └── location_utils.dart       # Geospatial calculations
└── widgets/
    ├── location_display.dart     # Location widget
    ├── status_indicator.dart     # Safety indicator
    └── status_message.dart       # Status text widget
```

### Service Layer

```
┌─────────────────┐
│   UI Layer      │  Tourist Client Screen, Map View
└────────┬────────┘
         │
┌────────▼────────────────────────────────────┐
│         Service Layer                       │
├─────────────────────────────────────────────┤
│  LocationService  │  ZoneService            │
│  SocketService    │  AlertService           │
│  SpatialCacheService                        │
└────────┬────────────────────┬───────────────┘
         │                    │
┌────────▼────────┐   ┌──────▼──────────┐
│  Backend API    │   │  MongoDB Atlas  │
│  (REST + WS)    │   │  (GeoIndexed)   │
└─────────────────┘   └─────────────────┘
```

---

## 🔗 Related Projects

This application is part of the **Geo-Guardian Ecosystem**:

### 🔧 Backend Server
**Repository:** [Geo-Guardian-Backend](https://github.com/MAHAVEER-IT/Geo-Guardian-Backend.git)  
- Node.js + Express backend
- MongoDB with geospatial indexing
- Socket.IO event handling
- RESTful API endpoints

### 👨‍💼 Admin Dashboard
**Repository:** [Geo-Guardian Admin](https://github.com/MAHAVEER-IT/Geo-Guardian.git)  
- Web-based admin panel
- Danger zone management
- Real-time monitoring
- Alert notifications

---

## 📥 Installation

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.8.1 or higher)
- [Dart SDK](https://dart.dev/get-dart) (3.0 or higher)
- Android Studio / VS Code with Flutter extensions
- Android/iOS device or emulator

### Setup Steps

1. **Clone the repository**
   ```bash
   git clone <your-repository-url>
   cd user
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure backend URL**
   
   Edit `lib/config/app_config.dart`:
   ```dart
   // For local development
   static const String baseUrl = 'http://YOUR_IP:5000';
   
   // For production
   static const String baseUrl = 'https://geo-guardian-backend.onrender.com';
   ```

4. **Add alert sound asset**
   
   Place your alert sound file in:
   ```
   assets/Sound/mixkit-repeating-arcade-beep-1084.wav
   ```

5. **Run the application**
   ```bash
   # Check connected devices
   flutter devices
   
   # Run on connected device
   flutter run
   
   # Build APK
   flutter build apk --release
   ```

---

## ⚙️ Configuration

### App Configuration

Key settings in `lib/config/app_config.dart`:

```dart
// GPS Settings
static const LocationAccuracy gpsAccuracy = LocationAccuracy.high;
static const int distanceFilter = 10; // meters

// Alert Settings
static const double proximityWarningDistance = 50.0; // meters
static const int alertThrottleSeconds = 30;
static const int vibrationDuration = 500; // milliseconds

// Map Settings
static const double defaultMapZoom = 15.0;
static const int maxGpsTrackPoints = 100;
```

### Permissions

Required permissions (automatically handled by packages):

**Android** (`android/app/src/main/AndroidManifest.xml`):
- `ACCESS_FINE_LOCATION`
- `ACCESS_COARSE_LOCATION`
- `INTERNET`
- `VIBRATE`

**iOS** (`ios/Runner/Info.plist`):
- `NSLocationWhenInUseUsageDescription`
- `NSLocationAlwaysUsageDescription`

---

## 📱 Usage

### First Launch

1. **Grant Permissions** - Allow location access when prompted
2. **Wait for GPS Lock** - App will fetch your current location
3. **View Safety Status** - Dashboard shows your safety level
4. **Explore Map** - Tap "View Map" to see danger zones

### While Using

- **Safe Zone (Green)** - You're in a safe area
- **Warning (Yellow)** - Approaching a danger zone (< 50m)
- **Danger (Red)** - Inside a danger zone
  - Continuous alert sound plays
  - Vibration feedback triggered
  - Real-time notification to backend

### Map Interactions

- **Pinch to Zoom** - Zoom in/out
- **Drag to Pan** - Explore different areas
- **Red Polygons** - Danger zones
- **Blue Marker** - Your current location
- **Blue Trail** - Your GPS track history

---

## 📚 Documentation

For detailed technical documentation, refer to:

- **Architecture Guide** - [ARCHITECTURE.md](ARCHITECTURE.md)
- **Setup Guide** - [SETUP_GUIDE.md](SETUP_GUIDE.md)
- **Map View Guide** - [MAP_VIEW_GUIDE.md](MAP_VIEW_GUIDE.md)
- **Proximity Alert System** - [PROXIMITY_ALERT_SYSTEM.md](PROXIMITY_ALERT_SYSTEM.md)

---

## 🤝 Contributing

Contributions are welcome! Please follow these guidelines:

1. **Fork the repository**
2. **Create a feature branch** (`git checkout -b feature/AmazingFeature`)
3. **Commit your changes** (`git commit -m 'Add some AmazingFeature'`)
4. **Push to the branch** (`git push origin feature/AmazingFeature`)
5. **Open a Pull Request**

### Code Style

- Follow [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style)
- Use meaningful variable names
- Add comments for complex logic
- Write unit tests for new features

---

## 🐛 Troubleshooting

### Common Issues

**Issue:** Location not updating  
**Solution:** Check GPS permissions and enable location services

**Issue:** Connection error to backend  
**Solution:** Verify `baseUrl` in `app_config.dart` and network connectivity

**Issue:** Alert sound not playing  
**Solution:** Ensure audio file exists in `assets/Sound/` and is declared in `pubspec.yaml`

**Issue:** Map not loading  
**Solution:** Check internet connection (OpenStreetMap requires network access)

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👥 Authors

**Mahaveer IT Team**

---

## 🙏 Acknowledgments

- [OpenStreetMap](https://www.openstreetmap.org/) for map tiles
- [Flutter](https://flutter.dev/) team for the amazing framework
- All contributors and testers

---

<div align="center">

**⭐ Star this repo if you find it useful!**

Made with ❤️ by Mahaveer IT Team

</div>
