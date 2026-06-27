@echo off
REM Chalo Dukaan - Build and Test Script for Windows

echo 🚀 Starting Chalo Dukaan Build and Test Process...

REM Check if Flutter is installed
flutter --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Flutter is not installed or not in PATH
    echo Please install Flutter from: https://docs.flutter.dev/get-started/install
    pause
    exit /b 1
)

echo [INFO] Checking Flutter installation...
flutter doctor

echo [INFO] Getting Flutter dependencies...
flutter pub get

echo [INFO] Running build runner for code generation...
flutter packages pub run build_runner build --delete-conflicting-outputs

echo [INFO] Analyzing code for issues...
flutter analyze

echo [INFO] Formatting code...
flutter format lib\ test\

echo [INFO] Running unit tests...
flutter test test\unit\ --coverage
if errorlevel 1 (
    echo [ERROR] Unit tests failed!
    pause
    exit /b 1
)

echo [INFO] Running widget tests...
flutter test test\widget\
if errorlevel 1 (
    echo [ERROR] Widget tests failed!
    pause
    exit /b 1
)

echo [INFO] Checking for connected devices...
flutter devices

set /p build_apk="Do you want to build release APK? (y/n): "
if /i "%build_apk%"=="y" (
    echo [INFO] Building release APK...
    flutter build apk --release
    if errorlevel 1 (
        echo [ERROR] APK build failed!
        pause
        exit /b 1
    ) else (
        echo [SUCCESS] APK build successful!
        echo [INFO] APK location: build\app\outputs\flutter-apk\app-release.apk
    )
)

set /p build_bundle="Do you want to build App Bundle for Play Store? (y/n): "
if /i "%build_bundle%"=="y" (
    echo [INFO] Building App Bundle...
    flutter build appbundle --release
    if errorlevel 1 (
        echo [ERROR] App Bundle build failed!
        pause
        exit /b 1
    ) else (
        echo [SUCCESS] App Bundle build successful!
        echo [INFO] App Bundle location: build\app\outputs\bundle\release\app-release.aab
    )
)

set /p run_app="Do you want to run the app on connected device? (y/n): "
if /i "%run_app%"=="y" (
    echo [INFO] Running app...
    flutter run --release
)

echo.
echo 🎉 Build and test process completed successfully!
echo.
echo 📱 Your Chalo Dukaan app is ready!
echo 📋 Next steps:
echo    1. Test the app thoroughly on physical device
echo    2. Check voice recognition in both English and Hindi
echo    3. Test PDF generation and WhatsApp sharing
echo    4. If everything works, prepare for Play Store upload
echo.
echo 📚 For deployment help, check DEPLOYMENT_GUIDE.md

pause
exit /b 0