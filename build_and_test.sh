#!/bin/bash

# Chalo Dukaan - Build and Test Script

set -e  # Exit on any error

echo "🚀 Starting Chalo Dukaan Build and Test Process..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Flutter is installed
print_status "Checking Flutter installation..."
if ! command -v flutter &> /dev/null; then
    print_error "Flutter is not installed or not in PATH"
    echo "Please install Flutter from: https://docs.flutter.dev/get-started/install"
    exit 1
fi

# Check Flutter doctor
print_status "Running Flutter doctor..."
flutter doctor

# Get dependencies
print_status "Getting Flutter dependencies..."
flutter pub get

# Generate code
print_status "Running build runner for code generation..."
flutter packages pub run build_runner build --delete-conflicting-outputs

# Analyze code
print_status "Analyzing code for issues..."
flutter analyze

if [ $? -eq 0 ]; then
    print_success "Code analysis passed!"
else
    print_warning "Code analysis found issues. Please fix them."
fi

# Format code
print_status "Formatting code..."
flutter format lib/ test/

# Run tests
print_status "Running unit tests..."
flutter test test/unit/ --coverage

if [ $? -eq 0 ]; then
    print_success "Unit tests passed!"
else
    print_error "Unit tests failed!"
    exit 1
fi

print_status "Running widget tests..."
flutter test test/widget/

if [ $? -eq 0 ]; then
    print_success "Widget tests passed!"
else
    print_error "Widget tests failed!"
    exit 1
fi

# Check for connected devices
print_status "Checking for connected devices..."
flutter devices

# Ask user if they want to build APK
read -p "Do you want to build release APK? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_status "Building release APK..."
    flutter build apk --release
    
    if [ $? -eq 0 ]; then
        print_success "APK build successful!"
        print_status "APK location: build/app/outputs/flutter-apk/app-release.apk"
        
        # Get APK size
        APK_SIZE=$(du -h build/app/outputs/flutter-apk/app-release.apk | cut -f1)
        print_status "APK size: $APK_SIZE"
    else
        print_error "APK build failed!"
        exit 1
    fi
fi

# Ask user if they want to build App Bundle
read -p "Do you want to build App Bundle for Play Store? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_status "Building App Bundle..."
    flutter build appbundle --release
    
    if [ $? -eq 0 ]; then
        print_success "App Bundle build successful!"
        print_status "App Bundle location: build/app/outputs/bundle/release/app-release.aab"
        
        # Get App Bundle size
        AAB_SIZE=$(du -h build/app/outputs/bundle/release/app-release.aab | cut -f1)
        print_status "App Bundle size: $AAB_SIZE"
    else
        print_error "App Bundle build failed!"
        exit 1
    fi
fi

# Ask user if they want to run the app
read -p "Do you want to run the app on connected device? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_status "Running app..."
    flutter run --release
fi

print_success "🎉 Build and test process completed successfully!"

echo ""
echo "📱 Your Chalo Dukaan app is ready!"
echo "📋 Next steps:"
echo "   1. Test the app thoroughly on physical device"
echo "   2. Check voice recognition in both English and Hindi"
echo "   3. Test PDF generation and WhatsApp sharing"
echo "   4. If everything works, prepare for Play Store upload"
echo ""
echo "📚 For deployment help, check DEPLOYMENT_GUIDE.md"

exit 0