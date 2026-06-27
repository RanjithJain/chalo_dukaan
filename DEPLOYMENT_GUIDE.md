# Chalo Dukaan - Deployment Guide

## 🚀 Complete Setup and Deployment Instructions

### Prerequisites Installation

#### 1. Install Flutter SDK

**Windows:**
```powershell
# Download Flutter SDK
# Visit: https://docs.flutter.dev/get-started/install/windows

# Extract to C:\flutter (or your preferred location)
# Add to PATH: C:\flutter\bin

# Verify installation
flutter --version
flutter doctor
```

**macOS:**
```bash
# Using Homebrew
brew install flutter

# Or download manually from flutter.dev
# Add to PATH in ~/.zshrc or ~/.bash_profile
export PATH="$PATH:/path/to/flutter/bin"

# Verify installation
flutter --version
flutter doctor
```

**Linux:**
```bash
# Download Flutter SDK
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.16.0-stable.tar.xz
tar xf flutter_linux_3.16.0-stable.tar.xz

# Add to PATH
echo 'export PATH="$PATH:/path/to/flutter/bin"' >> ~/.bashrc
source ~/.bashrc

# Verify installation
flutter --version
flutter doctor
```

#### 2. Install Android Studio

1. Download from: https://developer.android.com/studio
2. Install with default settings
3. Open Android Studio
4. Install Flutter and Dart plugins:
   - File → Settings → Plugins
   - Search and install "Flutter" and "Dart"

#### 3. Setup Android SDK
```bash
# Accept Android licenses
flutter doctor --android-licenses

# Verify Android setup
flutter doctor
```

### Project Setup

#### 1. Get Dependencies
```bash
cd chalo_dukaan
flutter pub get
```

#### 2. Generate Code (Riverpod)
```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

#### 3. Check for Issues
```bash
flutter doctor -v
flutter analyze
```

### Build and Run

#### Development Build
```bash
# Run on connected device/emulator
flutter run

# Run with hot reload
flutter run --hot

# Run in debug mode
flutter run --debug
```

#### Production Build

**Android APK:**
```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release

# Install APK on device
flutter install
```

**Android with signing:**
```bash
# Create keystore (first time only)
keytool -genkey -v -keystore ~/chalo-dukaan-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias chalo-dukaan

# Update android/app/build.gradle with signing config
# Build signed release
flutter build apk --release
flutter build appbundle --release
```

### Testing

#### Run All Tests
```bash
# Unit tests
flutter test test/unit/

# Widget tests  
flutter test test/widget/

# All tests
flutter test

# With coverage
flutter test --coverage
```

#### Test on Device
```bash
# List connected devices
flutter devices

# Run on specific device
flutter run -d <device-id>

# Install and test APK
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Permissions Setup

The app requires these permissions (already configured in AndroidManifest.xml):

- **Microphone** - Voice recognition
- **Storage** - PDF saving
- **Contacts** - WhatsApp sharing
- **Internet** - Voice services

### Build Troubleshooting

#### Common Issues and Fixes

**1. Flutter Doctor Issues:**
```bash
# Android license issues
flutter doctor --android-licenses

# PATH issues
echo $PATH  # Check if Flutter is in PATH

# SDK issues
flutter config --android-sdk /path/to/android/sdk
```

**2. Build Errors:**
```bash
# Clean build
flutter clean
flutter pub get
flutter build apk

# Gradle issues
cd android
./gradlew clean
cd ..
flutter build apk
```

**3. Dependency Issues:**
```bash
# Update dependencies
flutter pub upgrade

# Force update
flutter pub upgrade --major-versions

# Clear pub cache
flutter pub cache clean
flutter pub get
```

**4. Android Build Issues:**
```bash
# Check Android SDK
flutter doctor -v

# Update Android tools
# In Android Studio: Tools → SDK Manager → Update all

# Check Gradle version in android/gradle/wrapper/gradle-wrapper.properties
```

### Performance Optimization

#### Build Optimizations
```bash
# Optimize release build
flutter build apk --release --shrink

# Enable R8 obfuscation
# In android/app/build.gradle:
# android { buildTypes { release { minifyEnabled true } } }
```

#### App Size Reduction
```bash
# Build app bundle (smaller than APK)
flutter build appbundle --release

# Remove unused resources
flutter build apk --release --tree-shake-icons
```

### Deployment to Play Store

#### 1. Prepare App Bundle
```bash
flutter build appbundle --release
```

#### 2. Upload to Play Console
1. Go to Google Play Console
2. Create new app or select existing
3. Upload `build/app/outputs/bundle/release/app-release.aab`
4. Fill app details, screenshots, descriptions
5. Submit for review

#### 3. Required Play Store Assets
- App icon (512x512 PNG)
- Feature graphic (1024x500 PNG)  
- Screenshots (phone, tablet)
- App description in multiple languages
- Privacy policy URL

### App Signing Configuration

#### Create Signing Key
```bash
keytool -genkey -v -keystore chalo-dukaan-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias chalo-dukaan
```

#### Configure in android/app/build.gradle
```gradle
android {
    signingConfigs {
        release {
            keyAlias 'chalo-dukaan'
            keyPassword 'your-key-password'
            storeFile file('../../chalo-dukaan-release.jks')
            storePassword 'your-store-password'
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

### Production Checklist

- [ ] All tests passing
- [ ] No lint errors (`flutter analyze`)
- [ ] Permissions properly configured
- [ ] App icon and branding updated
- [ ] Release notes prepared
- [ ] Signed with production key
- [ ] Tested on multiple devices
- [ ] Privacy policy created
- [ ] Play Store assets prepared

### Monitoring & Analytics

Consider adding:
- Firebase Analytics
- Crashlytics
- Performance monitoring
- User feedback collection

### Version Management

```bash
# Update version in pubspec.yaml
version: 1.0.1+2  # version+build

# Tag release
git tag v1.0.1
git push origin v1.0.1
```

### Backup & Recovery

Important files to backup:
- `android/app/chalo-dukaan-release.jks` (signing key)
- `pubspec.yaml` (dependencies)
- Source code in version control
- Play Console credentials

---

## Quick Start Commands

```bash
# Complete setup
flutter pub get
flutter packages pub run build_runner build

# Run development
flutter run

# Build for production
flutter build appbundle --release

# Test everything
flutter test
flutter analyze
```

For any issues, check `flutter doctor -v` first!