# Dashboard Screen Implementation - Complete Guide

## Overview

A comprehensive Flutter Dashboard screen with task management using Riverpod state management and clean architecture. Features include task listing, creation, status management, sync status tracking, and offline support.

## Architecture Layers

### Domain Layer (`lib/features/task/domain/`)

**Entities:**
- [Task](lib/features/task/domain/entities/task.dart) - Core task model with:
  - `TaskStatus` enum: pending, inProgress, completed
  - `SyncStatus` enum: synced, syncing, failed, unsynced
  - `TaskPriority` enum: low, medium, high
  - Properties: id, title, description, status, syncStatus, priority, dueDate, timestamps

**Repositories:**
- [TaskRepository](lib/features/task/domain/repositories/task_repository.dart) - Abstract interface for task operations

**Use Cases:**
- [GetTasksUseCase](lib/features/task/domain/usecases/task_usecases.dart) - Fetch all tasks
- [CreateTaskUseCase](lib/features/task/domain/usecases/task_usecases.dart) - Create new task
- [UpdateTaskUseCase](lib/features/task/domain/usecases/task_usecases.dart) - Update task
- [DeleteTaskUseCase](lib/features/task/domain/usecases/task_usecases.dart) - Delete task

### Data Layer (`lib/features/task/data/`)

**Models:**
- [TaskModel](lib/features/task/data/models/task_model.dart) - Extends Task entity with:
  - JSON serialization (fromJson, toJson)
  - Hive storage (toHiveMap, fromHiveMap)

**Data Sources:**
- [LocalTaskDataSource](lib/features/task/data/repositories/task_repository_impl.dart) - Hive implementation
  - Manages local task persistence
  - CRUD operations on Hive boxes

### Presentation Layer (`lib/features/task/presentation/`)

**State Management:**
- [TaskState](lib/features/task/presentation/states/task_state.dart) - State classes:
  - `TaskLoading` - Loading state
  - `TaskData` - Contains list of tasks
  - `TaskError` - Error with message
  - Includes `when()` method for pattern matching

**Controller:**
- [TaskController](lib/features/task/presentation/controllers/task_controller.dart) - StateNotifier handling:
  - Fetching tasks
  - Creating new tasks
  - Updating task status
  - Updating sync status
  - Deleting tasks

**Providers:**
- [task_providers.dart](lib/features/task/presentation/providers/task_providers.dart) - Riverpod providers:
  - `taskRepositoryProvider` - Repository instance
  - `taskControllerProvider` - Main controller
  - `taskInitializerProvider` - Auto-initialization on app start

**Widgets:**
- [TaskCard](lib/features/task/presentation/widgets/task_card.dart) - Individual task display with:
  - Title and optional description
  - Status chip (Pending, In Progress, Completed)
  - Sync status chip with icon
  - Delete button
  - Action buttons (Mark Complete/In Progress)

**Screens:**
- [DashboardScreen](lib/features/task/presentation/screens/dashboard_screen.dart) - Main screen featuring:
  - AppBar with title
  - ListView of task cards
  - Empty state UI
  - Error handling with retry
  - Offline banner when no internet
  - FAB to create new task
  - Delete confirmation dialog
  - Create task dialog

## Key Features

### 1. Task Management
```dart
// Create task
ref.read(taskControllerProvider.notifier).createTask(
  'Buy groceries',
  description: 'Milk, Eggs, Bread',
);

// Update status
ref.read(taskControllerProvider.notifier).updateTaskStatus(
  taskId,
  TaskStatus.completed,
);

// Delete task
ref.read(taskControllerProvider.notifier).deleteTask(taskId);
```

### 2. Offline Support
- Detects internet connectivity using `ConnectivityService`
- Shows orange banner when offline
- Tasks remain accessible in offline mode
- Unsynced tasks marked with gray status

### 3. Status Management
**Task Status:**
- Pending (Orange) - New task
- In Progress (Blue) - Being worked on
- Completed (Green) - Finished

**Sync Status:**
- Synced (Green checkmark) - Synced to server
- Syncing (Blue sync icon) - Currently syncing
- Failed (Red error) - Sync failed
- Unsynced (Gray cloud-off) - Not synchronized

### 4. Local Storage
- Uses Hive for fast, efficient local storage
- Tasks box persists across sessions
- JSON serialization for data integrity
- Type-safe access via TaskModel

## File Structure

```
lib/features/task/
├── data/
│   ├── datasources/
│   ├── models/
│   │   └── task_model.dart
│   └── repositories/
│       └── task_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── task.dart
│   ├── repositories/
│   │   └── task_repository.dart
│   └── usecases/
│       └── task_usecases.dart
└── presentation/
    ├── controllers/
    │   └── task_controller.dart
    ├── providers/
    │   └── task_providers.dart
    ├── screens/
    │   └── dashboard_screen.dart
    ├── states/
    │   └── task_state.dart
    └── widgets/
        └── task_card.dart
```

## String Constants

All UI strings are centralized in [string_constants.dart](lib/core/constants/string_constants.dart):

```dart
// Tasks
static const String tasksTitle = 'Tasks';
static const String noTasksMessage = 'No tasks yet';
static const String loadingTasks = 'Loading tasks...';
static const String createNewTask = 'Create New Task';
static const String addTaskHint = 'Enter task title';
static const String offline = 'You are offline';
static const String pendingStatus = 'Pending';
static const String inProgressStatus = 'In Progress';
static const String completedStatus = 'Completed';
static const String syncedStatus = 'Synced';
static const String syncingStatus = 'Syncing...';
static const String failedStatus = 'Failed';
static const String unsyncedStatus = 'Unsynced';
static const String taskDeletedMessage = 'Task deleted';
```

## Size Constants

All dimensions are defined in [app_sizes.dart](lib/core/constants/app_sizes.dart):

```dart
// Padding, Margins, Font sizes, Icon sizes, Border radius, etc.
// Example usage:
padding: const EdgeInsets.all(AppSizes.paddingLarge),
fontSize: AppSizes.fontMedium,
size: AppSizes.iconSmall,
```

## Connectivity Integration

```dart
// Core provider for connectivity
final connectivityProviderStream = StreamProvider<bool>((ref) async* {
  final service = ref.watch(connectivityServiceProvider);
  yield await service.hasInternet();
  await for (final _ in service.getConnectivityStream()) {
    yield await service.hasInternet();
  }
});
```

## Dependencies

```yaml
# pubspec.yaml
dependencies:
  flutter_riverpod: ^2.4.0    # State management
  go_router: ^12.0.0          # Navigation
  hive_flutter: ^1.1.0        # Local database
  connectivity_plus: ^5.0.0   # Internet check
  uuid: ^4.0.0                # Task ID generation
```

## Usage Examples

### Initialize Tasks on App Start
```dart
// Automatically triggered by taskInitializerProvider
ref.listen(taskInitializerProvider, (previous, next) {
  // Auto-initialize
});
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

### Create Task
```dart
void _createTask() {
  final controller = ref.read(taskControllerProvider.notifier);
  controller.createTask('New Task', description: 'Task description');
}
```

### Update Task Status
```dart
ref.read(taskControllerProvider.notifier).updateTaskStatus(
  taskId,
  TaskStatus.completed,
);
```

## Material 3 Theming

The dashboard integrates with Material 3 design system:
- Dynamic color scheme
- Rounded corners
- Adaptive layouts
- Proper contrast ratios

## Performance Considerations

1. **ListView.builder** - Efficient scrolling with lazy loading
2. **Local Hive storage** - Fast read/write operations
3. **StateNotifier** - Efficient state updates
4. **Riverpod caching** - Provider results cached appropriately
5. **Async/await** - Non-blocking operations

## Testing Approaches

### Unit Tests
```dart
test('TaskController creates task', () async {
  final controller = TaskController(...);
  await controller.createTask('Test Task');
  expect(controller.state, isA<TaskData>());
});
```

### Widget Tests
```dart
testWidgets('DashboardScreen shows task list', (tester) async {
  await tester.pumpWidget(MyApp());
  expect(find.byType(TaskCard), findsWidgets());
});
```

## Future Enhancements

1. **Server Sync** - Add backend synchronization
2. **Filtering** - Filter by status, sync status
3. **Sorting** - Sort by date, priority, name
4. **Search** - Search tasks by title
5. **Categories** - Organize tasks by categories
6. **Due Dates** - Add and manage task deadlines
7. **Notifications** - Reminder notifications
8. **Cloud Backup** - Backup to cloud storage
9. **Sharing** - Share tasks with others
10. **Batch Operations** - Multi-select and bulk actions

## Troubleshooting

### Tasks not loading?
1. Check Hive initialization in splash screen
2. Verify database service setup
3. Check local datasource implementation

### Offline banner not showing?
1. Verify connectivity_plus setup
2. Check connectivityProviderStream provider
3. Ensure permissions in AndroidManifest/Info.plist

### UUID conflicts?
1. Ensure UUID package is installed (`flutter pub get`)
2. Check UUID v4 generation logic

## Notes

- Tasks are sorted by creation date (newest first)
- Empty state shows helpful icon and message
- Error states include retry button
- Delete confirmation prevents accidental removal
- Sync status provides clear feedback to users
- Offline mode allows continued task management
