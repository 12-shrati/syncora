# Syncora - Quick Start Guide

Get up and running with Syncora in 5 minutes! 🚀

## ⚡ 5-Minute Quick Start

### 1. Clone & Setup (2 minutes)

```bash
git clone https://github.com/yourusername/syncora.git
cd syncora
flutter pub get
```

### 2. Run the App (1 minute)

```bash
flutter run
```

### 3. Test It Out (2 minutes)

- **Tap +** button to create a task
- **Enter task title** in dialog
- **Tap Create** button
- **See task appear** in the list
- **Tap status** to change it (Pending → In Progress → Completed)
- **Tap delete** icon to remove task

**That's it! 🎉**

## 📱 App Tour

### Splash Screen (On First Launch)
- Shows app initialization
- Initializes local database
- Checks internet connectivity
- Navigates to Dashboard when complete

### Dashboard Screen
```
┌─────────────────────┐
│      TASKS          │    ← AppBar title
├─────────────────────┤
│                     │
│  ☁️ You are offline │    ← Offline banner (if no internet)
│                     │
│  ┌────────────────┐ │
│  │ Buy groceries  │ │
│  │ High ↑         │ │
│  │ Pending ⏳     │ │
│  │ Unsynced ☁️    │ │    ← Task card
│  │ [Complete]    │ │
│  └────────────────┘ │
│                     │
│  ┌────────────────┐ │
│  │ Another task   │ │
│  │ Medium →       │ │
│  │ In Progress ⚙️  │ │
│  │ Synced ✓       │ │
│  │ [Complete]    │ │
│  └────────────────┘ │
│                     │
└─────────────────────┘
         ⊕ FAB (Create)
```

## 🎯 Common Tasks

### Create a Task Programmatically

```dart
// Get controller
final controller = ref.read(taskControllerProvider.notifier);

// Create task
await controller.createTask(
  'Learn Flutter',
  description: 'Complete the Syncora project',
);
```

### Watch Task List

```dart
// In your widget
@override
Widget build(BuildContext context, WidgetRef ref) {
  final taskState = ref.watch(taskControllerProvider);

  return taskState.when(
    loading: () => Text('Loading...'),
    data: (tasks) => Text('${tasks.length} tasks'),
    error: (error) => Text('Error: $error'),
  );
}
```

### Update Task

```dart
// Update task to completed
await controller.updateTaskStatus(
  taskId,
  TaskStatus.completed,
);
```

### Delete Task

```dart
await controller.deleteTask(taskId);
```

## 🔍 Project at a Glance

### Key Directories

| Directory | Purpose |
|-----------|---------|
| `lib/core/` | Shared services, constants, providers |
| `lib/features/task/` | Task management feature |
| `lib/features/splash/` | Splash screen feature |
| `test/` | Unit and widget tests |

### Key Files

| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry point |
| `lib/core/constants/` | App strings & sizes |
| `lib/features/task/domain/entities/task.dart` | Task model |
| `lib/features/task/presentation/screens/dashboard_screen.dart` | Main UI |

## 🧠 Understanding the Code

### Clean Architecture Flow

```
User Action (UI)
    ↓
Presentation Layer (Screen/Widget)
    ↓
Controller (StateNotifier)
    ↓
Use Case (Business Logic)
    ↓
Repository (Abstract Interface)
    ↓
Data Source (Local Database)
    ↓
Local Storage (Hive)
```

### Example: Creating a Task

```
1. TAP CREATE BUTTON (UI)
   ↓
2. SHOW DIALOG (Screen)
   ↓
3. USER ENTERS TEXT & TAPS CREATE
   ↓
4. CALL CONTROLLER.createTask() (Controller)
   ↓
5. CONTROLLER CALLS USE CASE (Use Case)
   ↓
6. USE CASE CALLS REPOSITORY (Repository)
   ↓
7. REPOSITORY CALLS DATA SOURCE (Data Source)
   ↓
8. DATA SOURCE SAVES TO HIVE (Database)
   ↓
9. REFRESH TASK LIST (State Update)
   ↓
10. UI REBUILDS WITH NEW TASK (UI Update)
```

## 🎨 UI Components

### TaskCard Widget

The main task display widget:

```dart
TaskCard(
  task: task,
  onDelete: () => deleteTask(task.id),
  onStatusChanged: (newStatus) => updateStatus(task.id, newStatus),
)
```

**Features:**
- Title and description
- Status badge (Pending/In Progress/Completed)
- Sync status indicator
- Delete button
- Status update button

### DashboardScreen

Main app screen:
- Task list (ListView.builder)
- FAB to create tasks
- Offline banner
- Empty state
- Error handling

## 📊 Task Status Flow

```
┌──────────────┐
│   Pending    │
│  (Orange)    │
└──────┬───────┘
       │ Mark In Progress
       ↓
┌─────────────────┐
│  In Progress    │
│     (Blue)      │
└─────────┬───────┘
          │ Mark Complete
          ↓
┌──────────────────┐
│   Completed      │
│    (Green)       │
└──────────────────┘
```

## 🔄 Sync Status Meanings

| Status | Meaning | Icon |
|--------|---------|------|
| **Synced** | Uploaded to server | ✓ |
| **Syncing** | Currently uploading | ⟳ |
| **Failed** | Upload failed | ✗ |
| **Unsynced** | Not uploaded yet | ☁️ |

## 📱 Running on Different Platforms

```bash
# Android device/emulator
flutter run -d android

# iOS device/simulator
flutter run -d ios

# Web browser
flutter run -d chrome

# Desktop (Windows/macOS/Linux)
flutter run -d windows
# flutter run -d macos
# flutter run -d linux
```

## 🐞 Debugging Tips

### Check Device Connection

```bash
flutter devices
```

### Run with Verbose Output

```bash
flutter run -v
```

### Open DevTools

```bash
flutter pub global activate devtools
devtools
```

### View Logs

```bash
flutter logs
```

## ✅ Troubleshooting

### App won't start?
1. Run `flutter clean`
2. Run `flutter pub get`
3. Try again: `flutter run`

### Tasks not showing?
1. Create a task using the FAB
2. Check app logs: `flutter logs`
3. Verify Hive initialization

### Build errors?
1. `flutter clean`
2. `flutter pub get`
3. `flutter pub upgrade`

## 🚀 Next Steps

1. **Explore the code** - Start with `lib/main.dart`
2. **Try features** - Create/update/delete tasks
3. **Read documentation** - Check DASHBOARD_IMPLEMENTATION.md
4. **Make changes** - Modify and experiment
5. **Run tests** - `flutter test`
6. **Contribute** - Submit improvements!

## 📚 Learning Resources

- [Flutter Official Docs](https://flutter.dev/docs)
- [Riverpod Guide](https://riverpod.dev)
- [Clean Architecture](https://resocoder.com/flutter-clean-architecture)
- [Hive Database](https://docs.hivedb.dev)

## 🎯 Project Goals

✓ Learn clean architecture  
✓ Practice state management  
✓ Explore Riverpod  
✓ Build offline-first app  
✓ Create production-ready code  

## 💡 Pro Tips

1. **Use const constructors** - Improves performance
2. **Watch Riverpod state** - For reactive updates
3. **Test features** - Before adding more
4. **Follow naming** - Improves code readability
5. **Comment complex** - Logic, but not obvious code

## 🤝 Need Help?

- Check `CONTRIBUTING.md` for guidelines
- See `SETUP.md` for detailed setup
- Read `DASHBOARD_IMPLEMENTATION.md` for architecture
- Open an issue on GitHub
- Ask in discussions

---

**You're all set! Ready to build amazing tasks app! 🎉**

Enjoy coding with Flutter and Syncora! 🚀
