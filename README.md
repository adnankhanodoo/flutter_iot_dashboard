# Pathfinder IoT Mobile App

<div align="center">
  <h3>SMS Remote Integration - Android & iOS Mobile Application</h3>
  <p>Monitor and control your IoT infrastructure on the go</p>
</div>

---

## 📱 Features

### ✅ Device Management
- **View all devices** with real-time status updates
- **Filter devices** by status (Online, Offline, Error)
- **Search devices** by name, ID, site, or room
- **Device details** including hardware specs, network info
- **Control devices** - Turn on/off actuators, controllers
- **Refresh status** - Pull latest data from SMS Remote

### 🚨 Alert Management
- **View all alerts** with priority indicators
- **Acknowledge alerts** to mark as being investigated
- **Resolve alerts** with detailed resolution notes
- **Real-time push notifications** for critical alerts
- **Alert history** and tracking
- **Filter by state** (New, In Progress, Resolved)

### 🏢 Sites & Rooms
- **Browse sites** organized by client
- **View rooms** within each site
- **Device count** per site/room
- **Active alerts** per location
- **Hierarchical navigation**

### 📊 Dashboard
- **Overview statistics** at a glance
- **Total devices** count
- **Online/Offline** device counts
- **Active alerts** summary
- **Sites and rooms** totals
- **Refresh data** with pull-to-refresh

### 🔔 Push Notifications
- **Critical alerts** sent instantly
- **Device offline** notifications
- **Alert assignments** notifications
- **Customizable** notification settings

---

## 🚀 Quick Start

### Prerequisites
- Flutter SDK 3.16.0+ ([Install Flutter](https://flutter.dev/docs/get-started/install))
- Android Studio with Android SDK
- Firebase account (for push notifications)

### Installation

1. **Clone/Extract the project**
   ```bash
   cd pathfinder_iot_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Odoo Connection**
   
   Edit `lib/services/api_service.dart`:
   ```dart
   static const String baseUrl = 'https://your-odoo-server.com';
   static const String database = 'your_database_name';
   ```

4. **Setup Firebase** (Optional - for notifications)
   - Create Firebase project at https://console.firebase.google.com/
   - Add Android app with package `com.pathfinder.iot_app`
   - Download `google-services.json`
   - Place in `android/app/`

5. **Run the app**
   ```bash
   flutter run
   ```

---

## 📦 Building APK

### Debug Build (Testing)
```bash
flutter build apk --debug
# Output: build/app/outputs/flutter-apk/app-debug.apk
```

### Release Build (Production)

#### Option 1: Quick Build (unsigned)
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

#### Option 2: Signed Release (recommended)

1. **Generate keystore**
   ```bash
   keytool -genkey -v -keystore ~/pathfinder-release-key.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias pathfinder
   ```

2. **Create `android/key.properties`**
   ```properties
   storePassword=YOUR_PASSWORD
   keyPassword=YOUR_PASSWORD
   keyAlias=pathfinder
   storeFile=/full/path/to/pathfinder-release-key.jks
   ```

3. **Build signed APK**
   ```bash
   flutter build apk --release
   ```

#### Option 3: Split APKs (smaller downloads)
```bash
flutter build apk --split-per-abi --release
```

This creates 3 APKs:
- `app-armeabi-v7a-release.apk` (32-bit ARM)
- `app-arm64-v8a-release.apk` (64-bit ARM - recommended)
- `app-x86_64-release.apk` (64-bit Intel)

---

## 📋 Detailed Documentation

See **[BUILD_INSTRUCTIONS.md](BUILD_INSTRUCTIONS.md)** for:
- Complete Flutter setup guide
- Firebase configuration steps
- Signing and publishing process
- Troubleshooting common issues
- Google Play Store submission

---

## 🏗️ Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/                      # Data models
│   ├── device.dart
│   ├── alert.dart
│   └── site.dart
├── providers/                   # State management
│   ├── auth_provider.dart
│   ├── device_provider.dart
│   ├── alert_provider.dart
│   └── site_provider.dart
├── screens/                     # UI screens
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── home_screen.dart
│   ├── dashboard_screen.dart
│   ├── devices_screen.dart
│   ├── device_detail_screen.dart
│   ├── alerts_screen.dart
│   ├── alert_detail_screen.dart
│   └── sites_screen.dart
├── services/                    # API & services
│   └── api_service.dart
└── utils/                       # Utilities
    └── theme.dart
```

---

## 🔧 Configuration

### Update Server URL

Edit `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'https://your-server.com';
static const String database = 'your_db_name';
```

### Customize Branding

**App Name:**
- Edit `android/app/src/main/AndroidManifest.xml`
- Change `android:label="Pathfinder IoT"`

**Package Name:**
- Edit `android/app/build.gradle`
- Change `applicationId "com.pathfinder.iot_app"`

**Colors:**
- Edit `lib/utils/theme.dart`
- Modify `primaryColor`, `secondaryColor`, etc.

**App Icon:**
- Replace icons in `android/app/src/main/res/mipmap-*/ic_launcher.png`
- Or use [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons)

---

## 📱 Screenshots

The app includes:
- Modern Material Design UI
- Intuitive navigation with bottom tabs
- Real-time status indicators
- Interactive device controls
- Responsive layouts for all screen sizes

---

## 🔐 Security

- ✅ OAuth authentication with Odoo
- ✅ Secure API communication (HTTPS)
- ✅ Token-based session management
- ✅ Local credential encryption
- ✅ No sensitive data in logs

---

## 🐛 Troubleshooting

### App won't connect to server
1. Check server URL is correct (include https://)
2. Verify database name matches
3. Ensure server is accessible from mobile network
4. Check firewall/CORS settings on Odoo

### Push notifications not working
1. Verify `google-services.json` is in `android/app/`
2. Check Firebase Cloud Messaging is enabled
3. Ensure app has notification permissions
4. Test on physical device (not emulator)

### APK installation fails
1. Enable "Install from Unknown Sources" on Android
2. Check APK is not corrupted
3. Verify minimum SDK version (21+)

### Build errors
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter build apk
```

---

## 📞 Support

For issues or questions:
- **Documentation:** See BUILD_INSTRUCTIONS.md
- **Odoo Module:** Ensure IoT System Management module is installed
- **Technical Support:** Contact Pathfinder team

---

## 📄 License

© 2026 Pathfinder. All rights reserved.

---

## 🎯 Roadmap

Future enhancements:
- [ ] Offline mode with local caching
- [ ] Biometric authentication
- [ ] Advanced analytics and reports
- [ ] Custom alert rules
- [ ] Multi-language support
- [ ] Dark mode
- [ ] Widget for home screen

---

## ⚡ Performance Tips

- Enable R8 code shrinking (already configured)
- Use split APKs for smaller downloads
- Minimize dependencies
- Optimize images
- Use ProGuard rules

---

## 🙏 Acknowledgments

Built with:
- [Flutter](https://flutter.dev/) - UI framework
- [Provider](https://pub.dev/packages/provider) - State management
- [Firebase](https://firebase.google.com/) - Push notifications
- [Dio](https://pub.dev/packages/dio) - HTTP client

---

**Made with ❤️ by Pathfinder Team**
