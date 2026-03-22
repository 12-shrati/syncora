# Syncora - Task Synchronization App

A modern, production-ready Flutter application for task management and synchronization. Built with clean architecture, Riverpod state management, and offline-first capabilities.

![Flutter](https://img.shields.io/badge/Flutter-3.11+-blue.svg)
![Dart](https://img.shields.io/badge/Dart-3.11+-blue.svg)
![License](https://img.shields.io/badge/License-MIT-blue.svg)

## 📱 Overview

**Syncora** is a task management application that allows users to create, manage, and synchronize tasks across devices. The app works seamlessly in both online and offline modes, automatically syncing when connectivity is restored.

### Key Highlights
- 🚀 **Clean Architecture** - Scalable, maintainable, and testable codebase
- 💾 **Local Database** - Hive for fast, persistent local storage
- 🌐 **Offline-First** - Full functionality without internet connection
- ⚡ **Reactive State** - Riverpod for efficient state management
- 🎨 **Material 3** - Modern UI with beautiful Material Design
- 📶 **Connectivity Detection** - Real-time internet status monitoring
- 🔄 **Sync Status Tracking** - Clear indication of task sync status

## 🏗️ Architecture

### Clean Architecture Layers

```
Domain Layer
    ├── Entities (Task)
    ├── Repositories (Abstract)
    └── Use Cases (GetTasks, CreateTask, etc.)

Data Layer
    ├── Models (TaskModel)
    ├── Data Sources (LocalTaskDataSource)
    └── Repository Implementation

Presentation Layer
    ├── Controllers (StateNotifier)
    ├── Providers (Riverpod)
    ├── States (TaskState)
    ├── Screens (DashboardScreen)
    └── Widgets (TaskCard)
```

### Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_constants.dart
│   │   ├── string_constants.dart    # All UI strings
│   │   └── app_sizes.dart           # Design system sizes
│   ├── services/
│   │   ├── database_service.dart    # Hive initialization
│   │   └── connectivity_service.dart
│   ├── providers/
│   │   └── connectivity_provider.dart
│   ├── router/
│   │   └── app_router.dart          # GoRouter configuration
│   └── exports.dart                 # Centralized exports
│
├── features/
│   ├── splash/
│   │   ├── domain/
│   │   │   └── entities/splash_state.dart
│   │   ├── data/
│   │   ├── presentation/
│   │   │   ├── controllers/splash_controller.dart
│   │   │   ├── providers/splash_providers.dart
│   │   │   └── screens/splash_screen.dart
│   │   └── exports.dart
│   │
│   ├── task/
│   │   ├── domain/
│   │   │   ├── entities/task.dart
│   │   │   ├── repositories/task_repository.dart
│   │   │   └── usecases/task_usecases.dart
│   │   ├── data/
│   │   │   ├── models/task_model.dart
│   │   │   ├── datasources/
│   │   │   └── repositories/task_repository_impl.dart
│   │   ├── presentation/
│   │   │   ├── controllers/task_controller.dart
│   │   │   ├── providers/task_providers.dart
│   │   │   ├── states/task_state.dart
│   │   │   ├── screens/dashboard_screen.dart
│   │   │   └── widgets/task_card.dart
│   │   └── exports.dart
│   │
│   ├── dashboard/      # Legacy - Use task feature instead
│   ├── sync/           # Ready for implementation
│   └── ...other features
│
└── main.dart
```

## 🎯 Features

### ✅ Current Features

#### Task Management
- ✨ Create new tasks with title and description
- 📋 View all tasks in a beautiful list
- ✏️ Update task status (Pending → In Progress → Completed)
- 🗑️ Delete tasks with confirmation
- 📊 Track task status visually with color-coded badges
- 🎯 Set task priority (Low, Medium, High)
- 📅 Add due dates to tasks

#### Synchronization
- 🔄 Sync status tracking (Synced, Syncing, Failed, Unsynced)
- 📡 Real-time sync status indicators
- 🟢 Visual feedback for sync state

#### Offline Support
- 📴 Works perfectly offline
- 💾 Local Hive database persists all data
- 🔗 Shows offline banner when disconnected
- 🔄 Ready to sync when connectivity restored

#### UI/UX
- 🎨 Material 3 design system
- 📱 Responsive layouts
- ⚡ Smooth animations and transitions
- 🌙 Consistent design tokens (sizes, colors, typography)

#### Splash Screen
- ⏳ Beautiful initialization screen
- 🗄️ Database initialization
- 📶 Connectivity check
- ✅ Loading, Success, and Error states

### 🚧 Upcoming Features (Ready to Implement)
- Cloud synchronization with backend
- Firebase integration
- Task categories & tags
- Task search & filtering
- Recurring tasks
- Collaboration & sharing
- Push notifications
- Dark theme support

## 📦 Dependencies

```yaml
dependencies:
  # State Management
  flutter_riverpod: ^2.4.0        # Reactive state management
  riverpod: ^2.4.0                # Provider framework
  
  # Navigation
  go_router: ^12.0.0              # Type-safe routing
  
  # Local Database
  hive: ^2.2.3                    # Fast NoSQL database
  hive_flutter: ^1.1.0            # Flutter integration
  
  # Connectivity
  connectivity_plus: ^5.0.0       # Internet status monitoring
  
  # Utilities
  uuid: ^4.0.0                    # Unique ID generation
```

## 🚀 Getting Started

### Prerequisites
- Flutter 3.11.1 or higher
- Dart 3.11.1 or higher
- A code editor (VS Code, Android Studio, etc.)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/syncora.git
   cd syncora
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

   For specific device/platform:
   ```bash
   flutter run -d chrome          # Web
   flutter run -d emulator        # Android
   flutter run -d ios             # iOS
   ```

### First Run
- App will initialize Hive database on first launch
- Splash screen shows initialization progress
- Dashboard loads with empty task list ready for use

## 📚 Usage Examples

### Create a Task
```dart
final controller = ref.read(taskControllerProvider.notifier);
controller.createTask(
  'Buy groceries',
  description: 'Milk, Eggs, Bread',
);
```

### Update Task Status
```dart
controller.updateTaskStatus(taskId, TaskStatus.completed);
```

### Watch Task State
```dart
final taskState = ref.watch(taskControllerProvider);
taskState.when(
  loading: () => CircularProgressIndicator(),
  data: (tasks) => ListView(children: tasks),
  error: (msg) => Text('Error: $msg'),
);
```

### Delete Task
```dart
controller.deleteTask(taskId);
```

## 🏃 Running the App

### Development Mode
```bash
flutter run --debug
```

### Release Mode
```bash
flutter run --release
```

### Run on Specific Platform
```bash
# Android
flutter run -d android

# iOS
flutter run -d ios

# Web
flutter run -d chrome

# Windows
flutter run -d windows

# macOS
flutter run -d macos

# Linux
flutter run -d linux
```

## 🧪 Testing

### Run Unit Tests
```bash
flutter test
```

### Run Widget Tests
```bash
flutter test test/widget_test.dart
```

### Run All Tests with Coverage
```bash
flutter test --coverage
```

## 🏗️ Build Instructions

### Android
```bash
flutter build apk              # Debug APK
flutter build apk --release   # Release APK
flutter build appbundle       # Android App Bundle
```

### iOS
```bash
flutter build ios             # Debug
flutter build ios --release   # Release
```

### Web
```bash
flutter build web
```

### Desktop
```bash
flutter build windows
flutter build macos
flutter build linux
```

## 📖 Architecture Details

### Clean Architecture Principles

1. **Separation of Concerns** - Each layer has specific responsibilities
2. **Dependency Inversion** - Depend on abstractions, not implementations
3. **Testability** - Each component can be tested independently
4. **Maintainability** - Easy to add features and fix bugs
5. **Scalability** - Ready for growth and new features

### State Management with Riverpod

**Provider Types Used:**
- `Provider` - Immutable, computed values
- `StateNotifierProvider` - Mutable state with controller
- `FutureProvider` - Async operations
- `StreamProvider` - Real-time stream data

### Database Strategy

**Hive NoSQL Database:**
- 🔒 Encrypted storage support
- ⚡ Lightning-fast read/write
- 💾 Persistent across sessions
- 📦 Type-safe model storage
- 🔄 Supports complex data structures

## 🔧 Configuration

### Strings Management
All UI strings are centralized in `lib/core/constants/string_constants.dart` for:
- Easy localization setup
- Consistent terminology
- Single source of truth

### Design System
All sizes defined in `lib/core/constants/app_sizes.dart`:
- Padding & Margins
- Font Sizes
- Icon Sizes
- Border Radius
- Spacing values

## 🌐 Connectivity Handling

The app automatically:
1. Detects internet availability on startup
2. Monitors connectivity status in real-time
3. Displays offline banner when disconnected
4. Queues operations for sync when online
5. Updates UI based on connectivity status

## 🔐 Data Persistence

- Tasks stored locally using Hive
- JSON serialization for data integrity
- Automatic persistence on every operation
- Recovery mechanism for failed operations
- Data export/backup ready (feature pending)

## 📝 Code Style

Following Flutter/Dart best practices:
- Use `const` constructors where possible
- Never use mutable state directly
- Use final for variables
- Proper error handling with try-catch
- Documentation comments for public APIs
- Meaningful variable/function names

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Contribution Guidelines
- Follow the existing code style
- Add tests for new features
- Update documentation
- Keep commits atomic and meaningful

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🐛 Troubleshooting

### App won't start?
- Run `flutter clean`
- Delete `pubspec.lock`
- Run `flutter pub get`
- Check Flutter version: `flutter --version`

### Tasks not persisting?
- Verify Hive is initialized in splash screen
- Check device storage permissions
- Review database service logs

### Offline banner not showing?
- Check permissions in AndroidManifest.xml/Info.plist
- Verify connectivity_plus is properly initialized
- Test on actual device (emulator may have issues)

### Build errors?
- Run `flutter clean`
- Run `flutter pub get`
- Check for import issues
- Verify Flutter/Dart versions

## 📞 Support

For issues, questions, or suggestions:
- Open an issue on GitHub
- Check existing issues first
- Provide detailed reproduction steps

## 🎓 Learning Resources

This project demonstrates:
- Clean Architecture in Flutter
- Riverpod state management
- Local database with Hive
- Offline-first architecture
- Material 3 design
- GoRouter navigation
- Best practices in Flutter

Perfect for learning or as a starting template for Flutter projects!

## 🚀 Deployment

### Before Deployment
- [ ] Update version in pubspec.yaml
- [ ] Run full test suite
- [ ] Generate production build
- [ ] Test on multiple devices
- [ ] Update CHANGELOG
- [ ] Create GitHub release

### Production Checklist
- [ ] Enable ProGuard/R8 for Android
- [ ] Remove debug prints
- [ ] Set appropriate log levels
- [ ] Update app store metadata
- [ ] Configure analytics
- [ ] Set up crash reporting

## 📊 Project Statistics

- **Lines of Code**: 2000+
- **Features**: 10+
- **Supported Platforms**: iOS, Android, Web, macOS, Windows, Linux
- **Testing**: Unit & Widget tests ready
- **Documentation**: Comprehensive

## 🎯 Future Roadmap

- [ ] Backend API integration
- [ ] Cloud synchronization
- [ ] Team collaboration
- [ ] Advanced filtering
- [ ] Task templates
- [ ] Notifications
- [ ] Analytics & insights
- [ ] Mobile app optimization

---

**Made with ❤️ using Flutter & Dart**

For more information, check the documentation files:
- [SPLASH_IMPLEMENTATION.md](./SPLASH_IMPLEMENTATION.md) - Splash screen details
- [DASHBOARD_IMPLEMENTATION.md](./DASHBOARD_IMPLEMENTATION.md) - Dashboard & task management
