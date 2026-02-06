# Pathfinder IoT Mobile App - Build Instructions

## Prerequisites

### 1. Install Flutter SDK

**Windows:**
1. Download Flutter SDK from https://flutter.dev/docs/get-started/install/windows
2. Extract to `C:\src\flutter`
3. Add `C:\src\flutter\bin` to your PATH
4. Run `flutter doctor` to verify installation

**macOS:**
```bash
# Using Homebrew
brew install --cask flutter

# Or download manually from https://flutter.dev/docs/get-started/install/macos
```

**Linux:**
```bash
# Download and extract
cd ~
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.16.0-stable.tar.xz
tar xf flutter_linux_3.16.0-stable.tar.xz

# Add to PATH
export PATH="$PATH:`pwd`/flutter/bin"

# Run flutter doctor
flutter doctor
```

### 2. Install Android Studio

1. Download from https://developer.android.com/studio
2. Install Android SDK
3. Install Android SDK Command-line Tools
4. Accept Android licenses:
   ```bash
   flutter doctor --android-licenses
   ```

### 3. Setup Android Device/Emulator

**Option A: Physical Device**
1. Enable Developer Options on your Android phone
2. Enable USB Debugging
3. Connect phone to computer
4. Run: `flutter devices`

**Option B: Emulator**
1. Open Android Studio
2. Go to Tools → Device Manager
3. Create Virtual Device (Pixel 5 recommended)
4. Download System Image (Android 11+)

## Project Setup

### 1. Navigate to Project Directory

```bash
cd pathfinder_iot_app
```

### 2. Configure API Connection

Edit `lib/services/api_service.dart` and update:

```dart
static const String baseUrl = 'https://your-odoo-server.com'; // Your Odoo URL
static const String database = 'your_database_name';          // Your database name
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Verify Setup

```bash
flutter doctor -v
```

All checks should pass except iOS (only needed for iOS builds).

## Firebase Setup for Push Notifications

### 1. Create Firebase Project

1. Go to https://console.firebase.google.com/
2. Click "Add Project"
3. Enter project name: "Pathfinder IoT"
4. Follow the wizard

### 2. Add Android App

1. In Firebase Console, click "Add App" → Android
2. Enter package name: `com.pathfinder.iot_app`
3. Download `google-services.json`
4. Place it in `android/app/`

### 3. Enable Cloud Messaging

1. In Firebase Console → Cloud Messaging
2. Enable Firebase Cloud Messaging API
3. Note the Server Key for later

### 4. Update Android Configuration

The project is already configured, but verify these files exist:
- `android/app/google-services.json`
- `android/build.gradle` (classpath for google-services)
- `android/app/build.gradle` (apply plugin)

## Building the APK

### Debug APK (for testing)

```bash
# Build debug APK
flutter build apk --debug

# APK location:
# build/app/outputs/flutter-apk/app-debug.apk
```

### Release APK (for distribution)

#### Step 1: Create Keystore

```bash
# Generate keystore
keytool -genkey -v -keystore ~/pathfinder-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias pathfinder

# Enter password (remember this!)
# Fill in the details
```

#### Step 2: Configure Signing

Create `android/key.properties`:

```properties
storePassword=YOUR_KEYSTORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=pathfinder
storeFile=/path/to/pathfinder-release-key.jks
```

#### Step 3: Update build.gradle

Edit `android/app/build.gradle`:

```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    // ... existing config
    
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            shrinkResources true
        }
    }
}
```

#### Step 4: Build Release APK

```bash
# Build release APK
flutter build apk --release

# Build split APKs by ABI (smaller file size)
flutter build apk --split-per-abi --release

# APK locations:
# build/app/outputs/flutter-apk/app-release.apk
# build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk
# build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
# build/app/outputs/flutter-apk/app-x86_64-release.apk
```

### AAB (Android App Bundle - for Google Play)

```bash
# Build AAB
flutter build appbundle --release

# Location:
# build/app/outputs/bundle/release/app-release.aab
```

## Installing APK

### On Connected Device

```bash
# Install debug APK
flutter install

# Or use adb
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Manual Installation

1. Transfer APK to phone
2. Open file manager
3. Tap the APK file
4. Allow installation from unknown sources (if prompted)
5. Install

## App Customization

### 1. Change App Name

Edit `android/app/src/main/AndroidManifest.xml`:

```xml
<application
    android:label="Pathfinder IoT"
    ...>
```

### 2. Change App Icon

Replace these files with your logo:
- `android/app/src/main/res/mipmap-hdpi/ic_launcher.png` (72x72)
- `android/app/src/main/res/mipmap-mdpi/ic_launcher.png` (48x48)
- `android/app/src/main/res/mipmap-xhdpi/ic_launcher.png` (96x96)
- `android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png` (144x144)
- `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png` (192x192)

Or use [Flutter Launcher Icons](https://pub.dev/packages/flutter_launcher_icons):

```yaml
# pubspec.yaml
dev_dependencies:
  flutter_launcher_icons: ^0.13.1

flutter_launcher_icons:
  android: true
  ios: false
  image_path: "assets/icons/app_icon.png"
```

Then run:
```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

### 3. Change Package Name

Edit `android/app/build.gradle`:

```gradle
defaultConfig {
    applicationId "com.pathfinder.iot_app"  // Change this
    ...
}
```

### 4. Change App Theme Colors

Edit `lib/utils/theme.dart` to customize colors.

## Testing

### Run on Device/Emulator

```bash
# Run in debug mode
flutter run

# Run in release mode
flutter run --release

# Run with specific device
flutter run -d <device-id>
```

### Hot Reload

While app is running:
- Press `r` in terminal for hot reload
- Press `R` for hot restart
- Press `q` to quit

## Troubleshooting

### Error: "Unable to locate Android SDK"

```bash
# Set Android SDK path
export ANDROID_HOME=/path/to/android/sdk
export PATH=$PATH:$ANDROID_HOME/tools
export PATH=$PATH:$ANDROID_HOME/platform-tools
```

### Error: "Gradle build failed"

```bash
# Clean build
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk
```

### Error: "Execution failed for task ':app:lintVitalRelease'"

Add to `android/app/build.gradle`:

```gradle
android {
    lintOptions {
        checkReleaseBuilds false
        abortOnError false
    }
}
```

### Error: Firebase not configured

Make sure `google-services.json` is in `android/app/`

### App crashes on startup

Check logs:
```bash
flutter logs
# or
adb logcat
```

## Online Build Services (Alternative)

If you can't install Android Studio locally:

### 1. Codemagic (Free tier available)
- https://codemagic.io/
- Connect GitHub repo
- Automatic builds

### 2. GitHub Actions
- Setup GitHub workflow
- Builds APK on each commit

### 3. AppCircle
- https://appcircle.io/
- Free tier for open source

## Publishing to Google Play Store

### 1. Create Google Play Developer Account
- Cost: $25 one-time fee
- https://play.google.com/console

### 2. Prepare Store Listing
- App title
- Short description
- Full description
- Screenshots (phone, tablet)
- Feature graphic (1024x500)
- App icon (512x512)

### 3. Upload AAB

```bash
flutter build appbundle --release
```

Upload `build/app/outputs/bundle/release/app-release.aab`

### 4. Fill Required Information
- Content rating
- Privacy policy
- App category
- Pricing & distribution

### 5. Submit for Review
- Review process takes 1-7 days
- Fix any issues reported
- App will be published when approved

## Useful Commands

```bash
# Check Flutter version
flutter --version

# Upgrade Flutter
flutter upgrade

# List devices
flutter devices

# Analyze code
flutter analyze

# Run tests
flutter test

# Check app size
flutter build apk --analyze-size

# Clear cache
flutter clean

# Get dependencies
flutter pub get

# Upgrade dependencies
flutter pub upgrade
```

## Support

For issues or questions:
1. Check Flutter documentation: https://flutter.dev/docs
2. Stack Overflow: https://stackoverflow.com/questions/tagged/flutter
3. Pathfinder technical support

## Next Steps

1. Test the app thoroughly
2. Gather user feedback
3. Implement additional features
4. Optimize performance
5. Publish to Play Store

## License

© 2026 Pathfinder. All rights reserved.
