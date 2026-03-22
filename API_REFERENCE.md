# Syncora API Reference

Complete API documentation for Syncora's main components.

## Table of Contents

1. [Task Entity](#task-entity)
2. [Task Controller](#task-controller)
3. [Providers](#providers)
4. [Services](#services)
5. [Constants](#constants)

---

## Task Entity

### Class: `Task`

Located: `lib/features/task/domain/entities/task.dart`

Main domain entity representing a task.

#### Properties

```dart
final String id;                      // Unique identifier (UUID v4)
final String title;                   // Task title (required)
final String? description;            // Optional task description
final TaskStatus status;              // Current task status
final SyncStatus syncStatus;          // Sync state with server
final TaskPriority priority;          // Task priority level
final DateTime? dueDate;              // Optional due date
final DateTime createdAt;             // Creation timestamp
final DateTime? updatedAt;            // Last update timestamp
final DateTime? completedAt;          // Completion timestamp
```

#### Enums

```dart
enum TaskStatus {
  pending,      // New task, not started
  inProgress,   // Task is being worked on
  completed,    // Task is finished
}

enum SyncStatus {
  synced,       // Successfully synced to server
  syncing,      // Currently syncing
  failed,       // Sync failed
  unsynced,     // Not synchronized yet
}

enum TaskPriority {
  low,          // Low priority task
  medium,       // Medium priority task
  high,         // High priority task
}
```

#### Methods

##### `copyWith()`
Create a copy with modified fields.

```dart
Task copyWith({
  String? id,
  String? title,
  String? description,
  TaskStatus? status,
  SyncStatus? syncStatus,
  TaskPriority? priority,
  DateTime? dueDate,
  DateTime? createdAt,
  DateTime? updatedAt,
  DateTime? completedAt,
}) → Task
```

**Example:**
```dart
final updated = task.copyWith(
  status: TaskStatus.completed,
  updatedAt: DateTime.now(),
);
```

#### Equality

Tasks are equal if `id`, `title`, `status`, and `syncStatus` are equal.

```dart
Task task1 = Task(...);
Task task2 = Task(...);

if (task1 == task2) {
  // Tasks are equal
}
```

---

## Task Controller

### Class: `TaskController`

Located: `lib/features/task/presentation/controllers/task_controller.dart`

Main StateNotifier for task management. Handles all task operations.

#### State Type: `TaskState`

```dart
abstract class TaskState {
  T when<T>({
    required T Function() loading,
    required T Function(List<Task> tasks) data,
    required T Function(String message) error,
  }) => ...
}

class TaskLoading extends TaskState {}       // Loading state
class TaskData extends TaskState {           // Data loaded
  final List<Task> tasks;
}
class TaskError extends TaskState {          // Error occurred
  final String message;
}
```

#### Methods

##### `fetchTasks()`
Fetch all tasks from database.

```dart
Future<void> fetchTasks() async
```

**Example:**
```dart
final controller = ref.read(taskControllerProvider.notifier);
await controller.fetchTasks();
```

**Possible States:**
- `TaskLoading` - Fetching in progress
- `TaskData` - Tasks loaded successfully
- `TaskError` - Failed to fetch

---

##### `createTask()`
Create a new task.

```dart
Future<void> createTask(
  String title, {
  String? description,
}) async
```

**Parameters:**
- `title` (required) - Task title
- `description` (optional) - Task description

**Example:**
```dart
await controller.createTask(
  'Buy groceries',
  description: 'Milk, Eggs, Bread',
);
```

**Behavior:**
- Creates task with generated UUID
- Sets status to `TaskStatus.pending`
- Sets syncStatus to `SyncStatus.unsynced`
- Automatically refreshes task list
- Updates state to `TaskData` on success

---

##### `updateTaskStatus()`
Update task status (Pending → In Progress → Completed).

```dart
Future<void> updateTaskStatus(
  String taskId,
  TaskStatus status,
) async
```

**Parameters:**
- `taskId` (required) - Task ID to update
- `status` (required) - New status

**Example:**
```dart
await controller.updateTaskStatus(
  'task-id-123',
  TaskStatus.inProgress,
);
```

**Status Flow:**
```
Pending → In Progress → Completed
```

**Behavior:**
- Updates task status
- Sets `completedAt` if marking as completed
- Refreshes task list

---

##### `updateTaskSyncStatus()`
Update sync status.

```dart
Future<void> updateTaskSyncStatus(
  String taskId,
  SyncStatus syncStatus,
) async
```

**Parameters:**
- `taskId` (required) - Task ID
- `syncStatus` (required) - New sync status

**Example:**
```dart
await controller.updateTaskSyncStatus(
  'task-id-123',
  SyncStatus.syncing,
);
```

**Valid Sync States:**
- `SyncStatus.unsynced` - Not synchronized
- `SyncStatus.syncing` - Currently syncing
- `SyncStatus.synced` - Successfully synced
- `SyncStatus.failed` - Sync failed

---

##### `deleteTask()`
Delete a task.

```dart
Future<void> deleteTask(String taskId) async
```

**Parameters:**
- `taskId` (required) - Task ID to delete

**Example:**
```dart
await controller.deleteTask('task-id-123');
```

**Behavior:**
- Finds and deletes task from database
- Refreshes task list
- Shows notification to user

**Error Handling:**
- If task not found, silently continues
- Shows error state if database error

---

## Providers

### Riverpod Providers

Located: `lib/features/task/presentation/providers/task_providers.dart`

#### `taskRepositoryProvider`

Provides the task repository instance.

```dart
final taskRepositoryProvider = Provider<TaskRepository>
```

**Returns:** `TaskRepository` implementation

**Example:**
```dart
final repo = ref.watch(taskRepositoryProvider);
final tasks = await repo.getTasks();
```

---

#### `taskControllerProvider`

Main provider for `TaskController`.

```dart
final taskControllerProvider = StateNotifierProvider<TaskController, TaskState>
```

**Returns:** `TaskState` (reactive)
**Notifier:** `TaskController`

**Example:**
```dart
// Watch state
final taskState = ref.watch(taskControllerProvider);

// Access controller
final controller = ref.read(taskControllerProvider.notifier);
```

---

#### `taskInitializerProvider`

Auto-initializes tasks on first access.

```dart
final taskInitializerProvider = FutureProvider<void>
```

**Returns:** `Future<void>`

**Usage:**
```dart
ref.listen(taskInitializerProvider, (prev, next) {
  // Auto-initialize when provider is accessed
});
```

---

#### `connectivityProviderStream`

Located: `lib/core/providers/connectivity_provider.dart`

Real-time internet connectivity status.

```dart
final connectivityProviderStream = StreamProvider<bool>
```

**Returns:** `Stream<bool>` (true = online, false = offline)

**Example:**
```dart
final connectivity = ref.watch(connectivityProviderStream);

return connectivity.when(
  data: (isOnline) => Text(isOnline ? 'Online' : 'Offline'),
  loading: () => Text('Checking...'),
  error: (err, st) => Text('Error'),
);
```

---

## Services

### DatabaseService

Located: `lib/core/services/database_service.dart`

Manages Hive database initialization and access.

#### Static Methods

##### `initializeDatabase()`
Initialize Hive database (called on app startup).

```dart
static Future<void> initializeDatabase() async
```

**Throws:** `DatabaseInitializationException`

**Example:**
```dart
await DatabaseService.initializeDatabase();
```

---

##### `getTasksBox()`
Get tasks Hive box.

```dart
static Box<dynamic> getTasksBox()
```

**Returns:** Hive `Box` instance

**Example:**
```dart
final box = DatabaseService.getTasksBox();
final allData = box.values;
```

---

##### `getSettingsBox()`
Get settings Hive box.

```dart
static Box<dynamic> getSettingsBox()
```

**Returns:** Hive `Box` instance for settings

---

##### `closeDatabase()`
Close all Hive boxes (cleanup on app exit).

```dart
static Future<void> closeDatabase() async
```

---

### ConnectivityService

Located: `lib/core/services/connectivity_service.dart`

Checks and monitors internet connectivity.

#### Methods

##### `hasInternet()`
Check if device has internet connection.

```dart
Future<bool> hasInternet() async
```

**Returns:** `bool` (true = has internet, false = offline)

**Example:**
```dart
final service = ConnectivityService();
final hasInternet = await service.hasInternet();
```

---

##### `getConnectivityStream()`
Get real-time connectivity status stream.

```dart
Stream<ConnectivityResult> getConnectivityStream()
```

**Returns:** Stream of connectivity changes

**Example:**
```dart
final service = ConnectivityService();
service.getConnectivityStream().listen((result) {
  print('Connectivity changed: $result');
});
```

---

## Constants

### String Constants

Located: `lib/core/constants/string_constants.dart`

All UI strings are defined here.

#### Task-related Strings

```dart
StringConstants.tasksTitle              // "Tasks"
StringConstants.noTasksMessage          // "No tasks yet"
StringConstants.createNewTask           // "Create New Task"
StringConstants.addTaskHint             // "Enter task title"
StringConstants.offline                 // "You are offline"

// Status strings
StringConstants.pendingStatus           // "Pending"
StringConstants.inProgressStatus        // "In Progress"
StringConstants.completedStatus         // "Completed"

// Sync status strings
StringConstants.syncedStatus            // "Synced"
StringConstants.syncingStatus           // "Syncing..."
StringConstants.failedStatus            // "Failed"
StringConstants.unsyncedStatus          // "Unsynced"

// Actions
StringConstants.deleteTask              // "Delete"
StringConstants.markComplete            // "Mark Complete"
StringConstants.markInProgress          // "Mark In Progress"
StringConstants.taskDeletedMessage      // "Task deleted"
```

---

### Size Constants

Located: `lib/core/constants/app_sizes.dart`

Design system sizes for consistent spacing.

#### Size Categories

```dart
// Padding & Margins
AppSizes.paddingSmall           // 8.0
AppSizes.paddingMedium          // 12.0
AppSizes.paddingLarge           // 16.0
AppSizes.paddingXLarge          // 24.0

// Font Sizes
AppSizes.fontSmall              // 14.0
AppSizes.fontMedium             // 16.0
AppSizes.fontLarge              // 24.0
AppSizes.fontXLarge             // 32.0

// Icon Sizes
AppSizes.iconSmall              // 24.0
AppSizes.iconMedium             // 48.0
AppSizes.iconLarge              // 60.0
AppSizes.iconXLarge             // 80.0

// Spacing
AppSizes.spaceSmall             // 8.0
AppSizes.spaceMedium            // 12.0
AppSizes.spaceLarge             // 16.0
AppSizes.spaceXLarge            // 20.0
AppSizes.spaceXXLarge           // 24.0
AppSizes.spaceMassive           // 48.0

// Border Radius
AppSizes.borderRadiusSmall      // 8.0
AppSizes.borderRadiusMedium     // 12.0
AppSizes.borderRadiusLarge      // 16.0
AppSizes.borderRadiusXLarge     // 20.0
```

---

## Usage Examples

### Complete Example: Create and List Tasks

```dart
@override
Widget build(BuildContext context, WidgetRef ref) {
  // Watch task state
  final taskState = ref.watch(taskControllerProvider);
  final controller = ref.read(taskControllerProvider.notifier);

  return Scaffold(
    appBar: AppBar(title: Text(StringConstants.tasksTitle)),
    body: taskState.when(
      loading: () => CircularProgressIndicator(),
      data: (tasks) => ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          return TaskCard(
            task: tasks[index],
            onDelete: () => controller.deleteTask(tasks[index].id),
            onStatusChanged: (status) {
              controller.updateTaskStatus(tasks[index].id, status);
            },
          );
        },
      ),
      error: (error) => Center(child: Text('Error: $error')),
    ),
    floatingActionButton: FloatingActionButton(
      onPressed: () {
        controller.createTask('New Task');
      },
      child: Icon(Icons.add),
    ),
  );
}
```

### Error Handling Example

```dart
try {
  await controller.createTask('New Task');
} catch (e) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Error: $e')),
  );
}
```

### Offline Check Example

```dart
final connectivity = ref.watch(connectivityProviderStream);

connectivity.when(
  data: (isOnline) {
    if (!isOnline) {
      // Show offline warning
      showOfflineBanner();
    }
  },
  loading: () {},
  error: (err, st) {},
);
```

---

## Frequently Used Patterns

### Pattern 1: Watch and Rebuild

```dart
final state = ref.watch(taskControllerProvider);
// Widget rebuilds whenever state changes
```

### Pattern 2: Call Controller Action

```dart
final controller = ref.read(taskControllerProvider.notifier);
await controller.createTask('Task Title');
```

### Pattern 3: Listen to Changes

```dart
ref.listen(taskControllerProvider, (previous, current) {
  if (current is TaskError) {
    // Handle error
  }
});
```

### Pattern 4: Conditional UI

```dart
final state = ref.watch(taskControllerProvider);

return state.when(
  loading: () => LoadingWidget(),
  data: (tasks) => TaskListWidget(tasks),
  error: (msg) => ErrorWidget(msg),
);
```

---

## Error Handling

### Common Exceptions

```dart
Exception                           Description
─────────────────────────────────────────────────────
DatabaseInitializationException     Database init failed
LocalDataSourceException            Local storage error
ConnectivityException               Connectivity check failed
```

### Handling Errors

```dart
try {
  await controller.createTask('Task');
} on DatabaseInitializationException catch (e) {
  print('Database error: ${e.message}');
} on Exception catch (e) {
  print('Unknown error: $e');
}
```

---

## Performance Tips

1. **Use `const` constructors** - Reduces widget rebuilds
2. **Watch selectively** - Only watch needed providers
3. **Use `.when()` method** - Efficient pattern matching
4. **Cache computations** - Reuse expensive results
5. **Profile often** - Use DevTools to identify bottlenecks

---

## Additional Resources

- [Riverpod Documentation](https://riverpod.dev)
- [Hive Database Docs](https://docs.hivedb.dev)
- [Flutter Best Practices](https://flutter.dev/docs/testing)
- [Clean Architecture](https://resocoder.com/flutter-clean-architecture)

---

**Last Updated:** March 17, 2026
**Syncora Version:** 0.1.0
