# Geo-Guardian Tourist Client - Setup Guide

## 🚀 Quick Start

### 1. Install Dependencies
```bash
cd user
flutter pub get
```

### 2. Configure Backend URL

**Important:** The app needs to connect to your Node.js backend.

#### For Android Emulator:
- Use `http://10.0.2.2:5000` (already configured in the code)
- This is the special IP that maps to your computer's localhost

#### For Physical Device:
1. Find your computer's IP address:
   - **Windows:** Open CMD and run `ipconfig` → Look for "IPv4 Address"
   - **Mac/Linux:** Open Terminal and run `ifconfig` → Look for `inet`

2. Update [main.dart](lib/main.dart#L43):
   ```dart
   static const String baseUrl = 'http://YOUR_COMPUTER_IP:5000';
   ```
   Example: `http://192.168.1.100:5000`

3. Make sure your phone and computer are on the **same Wi-Fi network**

### 3. Run the Backend Server
```bash
cd ../GeoGuardian/server
npm install
npm start
```

### 4. Run the Flutter App
```bash
# From the user directory
flutter run
```

---

## 📱 How It Works

### **App Architecture**

```
┌─────────────────────────────────────┐
│     Tourist Client Flutter App      │
└─────────────────────────────────────┘
              │
              ├─► GPS Tracking (Geolocator)
              │   └─► Live location updates every 10m
              │
              ├─► Fetch Zones (HTTP)
              │   └─► GET /api/zones
              │   └─► Parse GeoJSON polygons
              │
              ├─► Point-in-Polygon Check
              │   └─► maps_toolkit library
              │   └─► Check if inside danger zone
              │
              └─► Alert System
                  ├─► Vibration (Haptic Feedback)
                  ├─► UI Update (Green ↔ Red)
                  └─► Socket.IO Emit
                      └─► 'mobile_danger_alert'
```

### **Key Features**

1. **Real-Time GPS Tracking**
   - Continuous location monitoring
   - High accuracy GPS
   - Updates every 10 meters

2. **Smart Danger Detection**
   - Downloads danger zones on app start
   - Uses mathematical Point-in-Polygon algorithm
   - Instant detection when crossing boundaries

3. **Alert System**
   - Visual: Green (Safe) / Red (Danger)
   - Haptic: Device vibration
   - Network: Socket.IO alert to backend

4. **Throttled Alerts**
   - Prevents spam (1 alert per entry)
   - Re-alerts after 30 seconds if still inside
   - Resets when exiting danger zone

---

## 🔧 Configuration Options

### Adjust GPS Accuracy
In [main.dart](lib/main.dart#L231), modify:
```dart
const locationSettings = LocationSettings(
  accuracy: LocationAccuracy.high,  // Options: low, medium, high, best
  distanceFilter: 10,                // Update frequency (meters)
);
```

### Change Alert Throttle Time
In [main.dart](lib/main.dart#L272), modify:
```dart
now.difference(lastAlertTime!).inSeconds > 30  // Change 30 to your value
```

### Backend URL
In [main.dart](lib/main.dart#L43), modify:
```dart
static const String baseUrl = 'http://YOUR_IP:5000';
```

---

## 🧪 Testing Guide

### 1. **Test on Android Emulator**
```bash
flutter run
```
- Use Android Studio's "Set Location" feature
- Tools → Location → Enter custom coordinates

### 2. **Test on Physical Device**
```bash
flutter run -d DEVICE_ID
```
- Walk around with your phone
- Or use GPS spoofing apps (for testing only)

### 3. **Create Test Danger Zones**
1. Open the Admin Panel: `http://localhost:5173`
2. Draw polygons on the map
3. Save zones to database
4. App will fetch them automatically

### 4. **Monitor Alerts**
- Check Flutter app console for debug logs
- Check backend server console for socket events
- Watch UI change from Green to Red

---

## 📦 Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `geolocator` | ^13.0.2 | GPS location tracking |
| `socket_io_client` | ^2.0.3+1 | Real-time communication |
| `http` | ^1.2.1 | API requests |
| `maps_toolkit` | ^3.0.0 | Point-in-Polygon math |
| `vibration` | ^2.0.0 | Haptic feedback |

---

## 🔒 Permissions

### Android (Already Configured)
- `ACCESS_FINE_LOCATION` - Precise GPS
- `ACCESS_COARSE_LOCATION` - Approximate location
- `ACCESS_BACKGROUND_LOCATION` - Background tracking
- `INTERNET` - API & Socket.IO
- `VIBRATE` - Haptic feedback

### iOS (Manual Setup Required)
Add to `ios/Runner/Info.plist`:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to detect if you enter danger zones</string>

<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>We need your location to protect you from danger zones</string>
```

---

## 🐛 Troubleshooting

### Problem: "Location permission denied"
**Solution:** Go to phone Settings → Apps → Geo-Guardian → Permissions → Enable Location

### Problem: "Failed to fetch zones"
**Solution:** 
1. Check backend is running: `curl http://YOUR_IP:5000/api/zones`
2. Update `baseUrl` in main.dart
3. Ensure phone and computer on same Wi-Fi

### Problem: "GPS not updating"
**Solution:**
1. Enable high-accuracy GPS in phone settings
2. Test outdoors (GPS struggles indoors)
3. Check location services are enabled

### Problem: Socket.IO not connecting
**Solution:**
1. Check backend logs for connection attempts
2. Verify CORS settings in backend
3. Ensure firewall allows port 5000

### Problem: No vibration on danger
**Solution:**
1. Check phone vibration is enabled
2. Some emulators don't support vibration
3. Test on physical device

---

## 🎯 Usage Flow

```
1. App Starts
   ↓
2. Request Location Permissions
   ↓
3. Fetch Danger Zones from Backend
   ↓
4. Initialize Socket.IO Connection
   ↓
5. Start GPS Tracking Stream
   ↓
6. For Each Location Update:
   - Check if inside any polygon
   - Update UI (Green/Red)
   - If Danger: Vibrate + Send Alert
   ↓
7. Continuous Monitoring...
```

---

## 📊 API Reference

### Backend Endpoints

#### GET /api/zones
Fetch all danger zones
```json
Response:
{
  "success": true,
  "zones": [
    {
      "_id": "...",
      "name": "Restricted Area",
      "geometry": {
        "type": "Polygon",
        "coordinates": [[[lng, lat], [lng, lat], ...]]
      }
    }
  ]
}
```

#### Socket Event: mobile_danger_alert
Emitted when user enters danger zone
```json
{
  "lat": 12.345678,
  "lng": 98.765432,
  "msg": "User entered danger zone!",
  "timestamp": "2026-02-19T10:30:00.000Z"
}
```

---

## 🚀 Production Deployment

### 1. Update Backend URL
Replace `10.0.2.2` with your production server URL

### 2. Build Release APK
```bash
flutter build apk --release
```

### 3. Build App Bundle (for Play Store)
```bash
flutter build appbundle --release
```

### 4. Configure Signing
Update `android/app/build.gradle` with your keystore details

---

## 📝 Code Structure

```
lib/
├── main.dart                    # Main app entry
    ├── GeoGuardianApp          # Material App
    ├── TouristClientScreen     # Main screen
    └── _TouristClientScreenState
        ├── State Variables
        ├── Lifecycle Methods
        ├── Initialization
        ├── Location Permission
        ├── Fetch Danger Zones
        ├── Socket.IO Setup
        ├── GPS Tracking
        ├── Danger Detection Logic
        ├── Alert Handlers
        └── UI Build
```

---

## 🎨 UI States

### Safe State (Green)
- Background: Light Green
- Icon: Check Circle
- Text: "SAFE"
- Status: "You are safe"

### Danger State (Red)
- Background: Red
- Icon: Warning
- Text: "DANGER!"
- Status: "DANGER ZONE!"
- Effect: Vibrates + Sends Alert

---

## 🔄 Update Workflow

### Change Backend IP:
1. Edit [main.dart](lib/main.dart#L43)
2. Hot restart app (not hot reload)

### Update Danger Zones:
1. Add/remove zones via Admin Panel
2. App auto-fetches on next restart
3. Or manually: Pull to refresh (if implemented)

### Modify UI Colors:
Edit [main.dart](lib/main.dart#L348):
```dart
final backgroundColor = isSafe 
    ? Colors.green.shade400   // Change this
    : Colors.red.shade600;    // And this
```

---

## 📚 Additional Resources

- [Geolocator Documentation](https://pub.dev/packages/geolocator)
- [Socket.IO Client Documentation](https://pub.dev/packages/socket_io_client)
- [Maps Toolkit Documentation](https://pub.dev/packages/maps_toolkit)
- [Flutter Location Permissions](https://developer.android.com/training/location/permissions)

---

## 🤝 Support

If you encounter issues:
1. Check debug console for error messages
2. Verify backend is accessible
3. Test location permissions
4. Ensure GPS is enabled and accurate

---

## 📄 License

Part of the Geo-Guardian project.

---

**Built with ❤️ using Flutter**
