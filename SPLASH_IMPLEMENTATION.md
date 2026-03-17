# Syncora - Splash Screen Implementation

## Overview

This implementation provides a complete Flutter splash screen using Riverpod state management with clean architecture principles. The splash screen handles app initialization including database setup and connectivity checks.

## Architecture

```
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart          # App-wide constants
│   ├── services/
│   │   ├── database_service.dart       # Hive database initialization
│   │   └── connectivity_service.dart   # Internet connectivity checks
│   ├── router/
│   │   └── app_router.dart             # GoRouter configuration
│   └── exports.dart                    # Centralized exports
├── features/
│   ├── splash/
│   │   ├── domain/
│   │   │   └── entities/
│   │   │       └── splash_state.dart   # SplashState, SplashSuccess, SplashError, SplashLoading
│   │   ├── presentation/
│   │   │   ├── controllers/
│   │   │   │   └── splash_controller.dart   # StateNotifier controller
│   │   │   ├── providers/
│   │   │   │   └── splash_providers.dart    # Riverpod providers
│   │   │   └── screens/
│   │   │       └── splash_screen.dart       # ConsumerWidget UI
│   │   ├── data/                            # (For future data layer)
│   │   └── exports.dart
│   ├── dashboard/
│   │   └── presentation/
│   │       └── screens/
│   │           └── dashboard_screen.dart    # Dashboard after splash
│   ├── task/
│   ├── sync/
│   └── ...
└── main.dart                                # App entry point
```

## Key Components

### 1. SplashState (Domain Layer)
Defines the state of the splash screen:
- `SplashLoading`: Initial loading state
- `SplashSuccess`: Initialization successful with internet status
- `SplashError`: Initialization failed with error details

### 2. SplashController (Presentation Layer)
StateNotifier that manages the splash flow:
```dart
// Initialize app with database and connectivity check
await controller.initializeApp();

// Retry on error
await controller.retryInitialization();
```

### 3. Riverpod Providers
- `connectivityServiceProvider`: Provides ConnectivityService
- `splashControllerProvider`: Provides SplashController and state
- `splashInitializerProvider`: Auto-initializes on first access

### 4. Services (Core Layer)

#### DatabaseService
- Initializes Hive database
- Manages tasks and settings boxes
- Handles database errors gracefully

#### ConnectivityService
- Checks internet connectivity
- Provides connectivity status stream
- Handles connectivity exceptions

### 5. SplashScreen (Presentation Layer)
ConsumerWidget with:
- **Loading UI**: Logo, app title, loading indicator
- **Success UI**: Completion checkmark with online/offline status
- **Error UI**: Error icon, message, and retry button

## Usage

### 1. Basic Setup

```dart
// main.dart already configured
// Just run: flutter pub get
```

### 2. Customize Splash Screen

```dart
// In splash_screen.dart, modify:
- App logo (replace "S" with your actual logo)
- Colors (gradient colors)
- Text content
- Animation duration
```

### 3. Add to Database

```dart
// Use DatabaseService to interact with boxes
import 'core/services/database_service.dart';

final box = DatabaseService.getTasksBox();
box.put('key', 'value');
```

### 4. Check Connectivity

```dart
// Use ConnectivityService
final service = ConnectivityService();
final hasInternet = await service.hasInternet();

// Or listen to connectivity changes
service.getConnectivityStream().listen((result) {
  // Handle connectivity change
});
```

## State Flow

```
App Launch
    ↓
SplashScreen (ConsumerWidget)
    ↓
splashInitializerProvider triggers initializeApp()
    ↓
SplashController.initializeApp()
    ├─ Initialize Database
    ├─ Check Connectivity
    └─ Update State
    ↓
State -> Success or Error
    ├─ Success: Navigate to Dashboard
    └─ Error: Show Error UI with Retry
```

## Dependencies

```yaml
flutter_riverpod: ^2.4.0      # State management
go_router: ^12.0.0            # Navigation
hive_flutter: ^1.1.0          # Local database
connectivity_plus: ^5.0.0     # Connectivity checks
```

## Error Handling

The implementation includes comprehensive error handling:

1. **Database Errors**: Caught and shown in error state
2. **Connectivity Errors**: Marked as network error for user guidance
3. **Retry Logic**: Users can retry via error UI button
4. **Graceful Degradation**: App works in offline mode (hasInternet: false)

## Next Steps

1. **Replace Logo**: Add your actual app logo in `_buildLoading()` and `_buildSuccess()`
2. **Add More Initialization**: Add other async tasks to `initializeApp()`
3. **Customize Colors**: Update gradient colors to match your brand
4. **Add Analytics**: Track splash screen duration and errors
5. **Implement Data Layer**: Add remote data sources under `features/splash/data/`

## Testing

```dart
// Test splash state changes
testWidgets('Splash screen shows loading', (tester) async {
  await tester.pumpWidget(MyApp());
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
});

// Test initialization
test('SplashController initializes database', () async {
  final controller = SplashController(
    connectivityService: MockConnectivityService(),
  );
  await controller.initializeApp();
  expect(controller.state, isA<SplashSuccess>());
});
```

## Notes

- `ProviderScope` wraps the app for Riverpod
- `ConsumerWidget` provides `ref` for accessing providers
- Navigation uses `go_router` for type-safe routing
- Database is initialized before navigation to dashboard
- Connectivity check is non-blocking (app works offline)
