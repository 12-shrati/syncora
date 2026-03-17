# Project Setup Guide

## 📋 Prerequisites

Before you begin, ensure you have:

- **Flutter SDK**: 3.11.1 or higher
  - [Install Flutter](https://flutter.dev/docs/get-started/install)
  - Verify: `flutter --version`

- **Dart SDK**: 3.11.1 or higher (comes with Flutter)
  - Verify: `dart --version`

- **Git**: Latest version
  - [Install Git](https://git-scm.com/)

- **Code Editor**:
  - VS Code (recommended with Flutter & Dart extensions)
  - Android Studio
  - IntelliJ IDEA

- **Development Environment**:
  - For Android: Android SDK, Android Studio
  - For iOS: Xcode (macOS only)
  - For Web: Any modern browser

## 🚀 Initial Setup

### 1. Clone Repository

```bash
# Clone the repository
git clone https://github.com/yourusername/syncora.git
cd syncora

# Or if using SSH
git clone git@github.com:yourusername/syncora.git
cd syncora
```

### 2. Install Dependencies

```bash
# Get packages
flutter pub get

# Upgrade packages
flutter pub upgrade

# Check for issues
flutter doctor
```

### 3. Verify Installation

```bash
# Run tests
flutter test

# Check app compiles
flutter pub get
```

## 🔧 Development Environment Setup

### Android Setup

```bash
# Check Android setup
flutter doctor -v

# Install Android SDK
# Via Android Studio or command line tool

# Accept licenses
flutter doctor --android-licenses
```

**Configuration:**
- Minimum SDK: API 21 (Android 5.0)
- Target SDK: API 34 (Android 14)
- Gradle: 8.0+

### iOS Setup

```bash
# Install iOS dependencies (macOS only)
cd ios
pod install
cd ..

# Check iOS setup
flutter doctor -v
```

**Configuration:**
- Minimum Deployment Target: iOS 12.0+
- Xcode: 14.0+

### Web Setup

```bash
# Enable web support
flutter config --enable-web

# Check web support
flutter config --list
```

### Emulator/Simulator Setup

**Android Emulator:**
```bash
# List available emulators
flutter emulators

# Create emulator
flutter emulators create --name MyEmulator

# Launch emulator
flutter emulators launch MyEmulator
```

**iOS Simulator (macOS):**
```bash
# List simulators
xcrun xctrace list devices

# Launch simulator
open -a Simulator
```

## 📦 Project Structure Overview

```
syncora/
├── lib/                          # Main application code
│   ├── core/                     # Shared/core functionality
│   │   ├── constants/            # App constants
│   │   ├── providers/            # Riverpod providers
│   │   ├── services/             # Services
│   │   └── router/               # Navigation
│   ├── features/                 # Feature modules
│   │   ├── splash/              # Splash screen feature
│   │   ├── task/                # Task management feature
│   │   └── ...other features
│   └── main.dart                 # App entry point
│
├── test/                         # Tests
│   ├── unit/
│   ├── widget/
│   └── integration/
│
├── assets/                       # Static resources
├── pubspec.yaml                  # Dependencies
├── analysis_options.yaml         # Lint rules
└── README.md                     # Documentation
```

## 🏃 Running the Application

### Basic Commands

```bash
# Run in debug mode
flutter run

# Run in release mode
flutter run --release

# Run in profile mode (performance testing)
flutter run --profile
```

### Platform-Specific Commands

```bash
# Android
flutter run -d android

# iOS
flutter run -d ios

# Web
flutter run -d chrome
flutter run -d firefox
flutter run -d edge
flutter run -d safari  # macOS only

# Desktop (requires enabling)
# macOS
flutter run -d macos

# Windows
flutter run -d windows

# Linux
flutter run -d linux
```

### Device/Emulator Management

```bash
# List available devices
flutter devices

# Run on specific device
flutter run -d <device-id>

# Run on all devices
flutter run -d all
```

## 🧪 Testing

### Run All Tests

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/features/task/task_controller_test.dart

# Run with coverage
flutter test --coverage

# Run with verbose output
flutter test -v
```

### Test Structure

```
test/
├── unit/
│   ├── features/
│   │   └── task/
│   │       ├── controllers/
│   │       └── repositories/
│   └── core/
├── widget/
│   └── features/
│       └── task/
│           └── screens/
└── integration/
    └── app_flow_test.dart
```

### Writing Tests

**Unit Test Example:**
```dart
test('TaskController creates task', () async {
  final controller = TaskController(...);
  await controller.createTask('Test Task');
  
  expect(controller.state, isA<TaskData>());
});
```

**Widget Test Example:**
```dart
testWidgets('DashboardScreen shows tasks', (tester) async {
  await tester.pumpWidget(const MyApp());
  
  expect(find.byType(TaskCard), findsWidgets());
});
```

## 🔍 Code Quality

### Lint Analysis

```bash
# Run linter
flutter analyze

# Analyze specific file
flutter analyze lib/main.dart

# Fix issues automatically
dart fix --apply
```

### Code Formatting

```bash
# Format all files
dart format .

# Format specific file
dart format lib/main.dart

# Check formatting
dart format --dry-run .
```

### Custom Lint Rules

Rules defined in `analysis_options.yaml`:
- No unnecessary imports
- Proper naming conventions
- Const constructors where possible
- Proper documentation

## 📱 Building for Release

### Android Build

```bash
# Build APK (debug)
flutter build apk --debug

# Build APK (release)
flutter build apk --release

# Build app bundle (for Play Store)
flutter build appbundle --release

# Build universal APK
flutter build apk --release --split-per-abi
```

### iOS Build

```bash
# Build for device
flutter build ios --release

# Build for simulator
flutter build ios --debug --simulator

# Create IPA
cd ios
xcodebuild -workspace Runner.xcworkspace -scheme Runner -configuration Release -derivedDataPath build -arch arm64 -sdk iphoneos -allowProvisioningUpdates
cd ..
```

### Web Build

```bash
# Build web
flutter build web

# Build web (optimized)
flutter build web --release

# Build web (PWA)
flutter build web --pwa
```

## 🔐 Environment Configuration

### Environment Variables

Create `.env` file in root (don't commit):
```
API_URL=https://api.example.com
API_KEY=your_secret_key
DEBUG_MODE=false
```

Access in code:
```dart
const apiUrl = String.fromEnvironment('API_URL');
```

### Build Flavors

Create flavor configurations for dev/staging/prod:

```bash
# Debug build with flavor
flutter run --flavor dev -t lib/main_dev.dart

# Release build with flavor
flutter build apk --flavor prod -t lib/main_prod.dart
```

## 🐛 Debugging

### Debug Commands

```bash
# Enable verbose logging
flutter run -v

# Debug in verbose mode
flutter run --verbose

# Use DevTools
flutter pub global activate devtools
devtools

# Take screenshot
flutter screenshot
```

### DevTools Features

```bash
# Open DevTools
flutter pub global run devtools

# Features:
# - Widget Tree Inspector
# - Memory Profiler
# - CPU Profiler
# - Network Monitor
# - Logging
```

### Common Issues

**"flutter" not found:**
```bash
# Add Flutter to PATH
export PATH="$PATH:/path/to/flutter/bin"
```

**Pod install failures (iOS):**
```bash
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..
```

**Gradle build failures (Android):**
```bash
flutter clean
flutter pub get
flutter build apk
```

## 📊 Performance Optimization

### Building for Performance

```bash
# Profile build
flutter build apk --profile

# Run performance tests
flutter test --profile
```

### Monitoring Performance

- Use DevTools -> Performance tab
- Monitor frame rates (target: 60 FPS)
- Check memory usage
- Monitor CPU usage

### Performance Tips

1. Use `const` constructors
2. Implement efficient ListView with `.builder`
3. Cache heavy computations
4. Use selectors in Riverpod
5. Profile before optimizing

## 🚀 CI/CD Setup

### GitHub Actions

Create `.github/workflows/flutter.yml`:

```yaml
name: Flutter CI

on: [push, pull_request]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: subosito/flutter-action@v1
        with:
          flutter-version: '3.11.0'
      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test --coverage
      - run: flutter build apk --release
```

## 📖 Documentation

- [SPLASH_IMPLEMENTATION.md](./SPLASH_IMPLEMENTATION.md) - Splash screen details
- [DASHBOARD_IMPLEMENTATION.md](./DASHBOARD_IMPLEMENTATION.md) - Dashboard details
- [CONTRIBUTING.md](./CONTRIBUTING.md) - Contribution guide

## 🤝 Getting Help

1. **Check existing issues** - Solution might already exist
2. **Review documentation** - Most questions answered
3. **Ask in discussions** - Community help
4. **Open new issue** - With detailed information

## ✅ Development Checklist

Before committing:
- [ ] Code follows style guidelines
- [ ] Tests pass (`flutter test`)
- [ ] No linting issues (`flutter analyze`)
- [ ] Code is formatted (`dart format .`)
- [ ] Documentation updated
- [ ] Commits are meaningful

## 🔄 Workflow Summary

```bash
# 1. Create feature branch
git checkout -b feature/my-feature

# 2. Make changes
# ... edit files

# 3. Run tests
flutter test

# 4. Format and lint
dart format .
flutter analyze

# 5. Commit changes
git add .
git commit -m "feat: add my feature"

# 6. Push to remote
git push origin feature/my-feature

# 7. Open Pull Request on GitHub
```

---

**Happy coding! 🎉**

For more help, refer to [Flutter Documentation](https://flutter.dev/docs).
