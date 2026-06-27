# Chalo Dukaan - Voice-Powered Billing App

A Flutter application designed for shopkeepers to create bills using voice commands in both English and Hindi. The app features a voice-first interface, automatic bill generation, PDF creation, and WhatsApp sharing capabilities.

## 🎯 Features

### Voice Recognition
- **Multi-language Support**: English and Hindi voice commands
- **Natural Language Processing**: Understands conversational commands
- **Real-time Voice Feedback**: Speaks responses in both languages

### Billing System
- **Voice-driven Billing**: Create bills by speaking naturally
- **Smart Order Parsing**: "2 bottle 100" → 2 bottles @ ₹100 each = ₹200
- **Automatic Calculations**: Real-time total calculation
- **Item Management**: Add, edit, or remove items

### PDF Generation & Sharing
- **Professional Bill PDFs**: Clean, formatted bill layout
- **WhatsApp Integration**: Share bills directly to WhatsApp
- **Print Support**: Print bills using system print dialog
- **Local Storage**: Save bills for future reference

### Database
- **SQLite Database**: Local bill storage
- **Bill History**: Access previous bills
- **Data Persistence**: Reliable local data storage

## 🗣️ Voice Commands

### Creating New Bill
- "नया बिल बनाओ" (Naya bill banao)
- "New bill"
- "Create new bill"

### Adding Items
- "2 bottle 100" → 2 bottles @ ₹100 each
- "3 item rate 50" → 3 items @ ₹50 each
- "5 books with rate 25.50" → 5 books @ ₹25.50 each

### Actions
- **WhatsApp**: "WhatsApp", "WhatsApp kar", "Share WhatsApp"
- **Print**: "Print", "Print kar", "Print karna hai"

## 🏗️ Architecture

The app follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── core/                   # Core functionality
│   ├── constants/         # App constants
│   ├── database/          # Database setup
│   ├── errors/            # Error handling
│   ├── services/          # Core services (Speech, PDF, etc.)
│   └── utils/             # Utility functions
├── data/                   # Data layer
│   ├── datasources/       # Data sources (Local DB)
│   ├── models/            # Data models
│   └── repositories/      # Repository implementations
├── domain/                 # Domain layer
│   ├── entities/          # Business entities
│   ├── repositories/      # Repository interfaces
│   └── usecases/          # Business logic
└── presentation/           # Presentation layer
    ├── pages/             # UI screens
    ├── widgets/           # Reusable widgets
    └── providers/         # State management (Riverpod)
```

## 🛠️ Tech Stack

- **Framework**: Flutter 3.10+
- **State Management**: Riverpod
- **Database**: SQLite (sqflite)
- **Voice Recognition**: speech_to_text
- **Text-to-Speech**: flutter_tts
- **PDF Generation**: pdf + printing
- **Sharing**: share_plus
- **Contacts**: flutter_contacts
- **Architecture**: Clean Architecture with Repository Pattern

## 📱 Installation & Setup

### Prerequisites

1. **Install Flutter SDK**
   ```bash
   # Download from https://flutter.dev/docs/get-started/install
   # Add Flutter to your PATH
   flutter --version  # Verify installation
   ```

2. **Android Studio** (for Android development)
   - Download from https://developer.android.com/studio
   - Install Flutter and Dart plugins

### Project Setup

1. **Clone/Create the project**:
   ```bash
   # If cloning, replace with your repository URL
   git clone <your-repo-url>
   cd chalo_dukaan
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Generate code** (for Riverpod):
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Run the app**:
   ```bash
   flutter run
   ```

### Android-specific Setup

The `android/app/src/main/AndroidManifest.xml` includes all necessary permissions:
- Microphone access
- Storage permissions
- Contacts access
- Internet access (for WhatsApp sharing)

## 🧪 Testing

### Run Unit Tests
```bash
flutter test test/unit/
```

### Run Widget Tests
```bash
flutter test test/widget/
```

### Run All Tests
```bash
flutter test
```

### Generate Test Coverage
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## 🎮 How to Use

### First Time Setup
1. Launch the app
2. Grant microphone and storage permissions
3. Wait for "चलो दुकान में आपका स्वागत है" welcome message

### Creating a Bill
1. **Start**: Tap microphone and say "नया बिल बनाओ" or "New bill"
2. **Add Items**: Say your order, e.g., "2 bottle 100"
3. **Review**: The app shows parsed items and total amount
4. **Save**: Bill is automatically saved

### Sharing & Printing
1. After bill creation, the app asks: "WhatsApp करना है या Print करना है?"
2. **WhatsApp**: Say "WhatsApp" to share via WhatsApp
3. **Print**: Say "Print" to print the bill
4. Or use the on-screen buttons

### Voice Commands Format

```
Pattern: [Quantity] [Item Name] [Rate]
Examples:
- "2 bottle 100" → 2 bottles @ ₹100 = ₹200
- "5 pen 10" → 5 pens @ ₹10 = ₹50
- "1 item 99.50" → 1 item @ ₹99.50 = ₹99.50
```

## 🔧 Configuration

### Voice Settings
- **Language**: English (India) - supports Hindi words
- **Timeout**: 10 seconds listening timeout
- **Speech Rate**: 0.5 (slower for clarity)

### Database
- **Location**: App documents directory
- **File**: `chalo_dukaan.db`
- **Auto-backup**: Handled by Android system

## 🐛 Troubleshooting

### Voice Recognition Issues
1. **Check Permissions**: Ensure microphone permission is granted
2. **Network**: Voice recognition may need internet connectivity
3. **Background Apps**: Close other apps using microphone
4. **Noise**: Use in quiet environment for better recognition

### Build Issues
1. **Clean Build**: `flutter clean && flutter pub get`
2. **Gradle Issues**: Check Android SDK and build tools
3. **Dependencies**: Run `flutter doctor` to check setup

### Common Errors
- **Permission Denied**: Check AndroidManifest.xml permissions
- **Build Failed**: Ensure minimum SDK version is 21+
- **Voice Not Working**: Test on physical device (emulator limitations)

## 📋 Supported Platforms

- ✅ **Android** (API 21+)
- ⏳ **iOS** (requires additional setup for voice permissions)
- ❌ **Web** (limited voice support)
- ❌ **Desktop** (not optimized)

## 🚀 Future Enhancements

- [ ] Multiple language support (Regional languages)
- [ ] Cloud synchronization
- [ ] Inventory management integration
- [ ] Customer database
- [ ] Advanced reporting
- [ ] Barcode scanning integration
- [ ] Payment integration

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📞 Support

For support, create an issue in the repository or contact the development team.

---

**Made with ❤️ for Indian shopkeepers**

*"आवाज़ से बनाएं बिल, आसान हो जाए काम!"*