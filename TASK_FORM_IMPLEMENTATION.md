# Task Form Implementation Guide

Complete documentation for the Task Form screen feature in Syncora.

## Overview

The Task Form Screen provides a comprehensive interface for creating and editing tasks with support for:
- Title and description input
- Priority level selection (Low, Medium, High)
- Due date picker
- Real-time form validation
- Loading states during save operations
- Error handling and recovery
- Navigation after successful save

---

## Architecture

### File Structure

```
lib/features/task/
├── domain/
│   ├── entities/
│   │   └── task.dart (updated with priority & dueDate)
│   └── usecases/
│       └── task_usecases.dart
├── data/
│   ├── models/
│   │   └── task_model.dart (updated with priority & dueDate)
│   └── repositories/
│       └── task_repository_impl.dart
└── presentation/
    ├── screens/
    │   ├── task_form_screen.dart (NEW)
    │   └── Task_screen.dart (updated)
    ├── controllers/
    │   ├── task_controller.dart
    │   └── task_form_controller.dart (NEW)
    ├── providers/
    │   ├── task_providers.dart (updated)
    ├── states/
    │   ├── task_state.dart
    │   └── task_form_state.dart (NEW)
    └── widgets/
        └── task_card.dart (updated)
```

---

## Data Model Changes

### Task Entity (Updated)

**File:** `lib/features/task/domain/entities/task.dart`

Added fields:
```dart
enum TaskPriority { low, medium, high }

class Task {
  // ... existing fields ...
  final TaskPriority priority;      // New: Priority level
  final DateTime? dueDate;          // New: Task due date
  // ... rest of class ...
}
```

### TaskModel (Updated)

**File:** `lib/features/task/data/models/task_model.dart`

Added serialization for new fields:
```dart
List<Task> tasks = [
  TaskModel(
    id: '123',
    title: 'Buy groceries',
    priority: TaskPriority.high,
    dueDate: DateTime(2026, 3, 25),
  ),
];
```

---

## State Management

### TaskFormState

**File:** `lib/features/task/presentation/states/task_form_state.dart`

Form state management using pattern matching:

```dart
abstract class TaskFormState {
  T when<T>({
    required T Function(TaskFormData data) form,
    required T Function() loading,
    required T Function(String message) error,
  });
}

class TaskFormData extends TaskFormState {
  final String title;
  final String? description;
  final TaskPriority priority;
  final DateTime? dueDate;
  final bool isLoading;
  final String? error;
  final Task? editingTask;  // null if creating, set if editing
  
  bool get isValid => title.isNotEmpty && title.length >= 3;
}
```

**State Usage:**
```dart
final state = ref.watch(taskFormControllerProvider);

state.when(
  form: (data) => buildFormUI(data),        // Display form
  loading: () => buildLoadingUI(),          // Show spinner
  error: (msg) => buildErrorUI(msg),        // Show error
);
```

---

## Controller

### TaskFormController

**File:** `lib/features/task/presentation/controllers/task_form_controller.dart`

Manages form logic and task persistence:

```dart
class TaskFormController extends StateNotifier<TaskFormState> {
  // Update form fields
  void updateTitle(String title)
  void updateDescription(String? description)
  void updatePriority(TaskPriority priority)
  void updateDueDate(DateTime? dueDate)
  
  // Save task (create or update)
  Future<void> saveTask()
  
  // Clear form
  void clearForm()
}
```

**Key Features:**
- ✅ Validation: Title must be 3+ characters
- ✅ Create Mode: Generates UUID, sets timestamps
- ✅ Edit Mode: Preserves original ID, updates timestamps
- ✅ Auto-mark for sync: Sets `syncStatus = unsynced`
- ✅ Error handling: Displays user-friendly messages
- ✅ Loading state: Prevents multiple submissions

---

## Providers

### Task Form Provider

**File:** `lib/features/task/presentation/providers/task_providers.dart`

```dart
// Stores which task is being edited (null if creating)
final editingTaskProvider = StateProvider<Task?>((ref) => null);

// Form controller with edit task support
final taskFormControllerProvider = StateNotifierProvider<TaskFormController, TaskFormState>(
  (ref) {
    final editingTask = ref.watch(editingTaskProvider);
    return TaskFormController(
      createTaskUseCase: ref.watch(createTaskUseCaseProvider),
      updateTaskUseCase: ref.watch(updateTaskUseCaseProvider),
      editingTask: editingTask,  // Pre-fill if editing
    );
  },
);
```

---

## Screens

### TaskFormScreen

**File:** `lib/features/task/presentation/screens/task_form_screen.dart`

Complete form UI with all fields and validation:

#### Fields:

1. **Title (Required)**
   - TextInput: Title text field
   - Validation: Min 3 characters
   - Error display: "Title is required"

2. **Description (Optional)**
   - TextInput: Multi-line description
   - Validation: None (optional field)

3. **Priority (Required)**
   - Dropdown: Low / Medium / High
   - Icons: ↓ / → / ↑
   - Colors: Green / Orange / Red

4. **Due Date (Optional)**
   - DatePicker: Select future date
   - Display: Formatted as "MMM dd, yyyy"
   - Clear button: Remove selected date

#### UI Features:

- **Loading State**: Shows spinner on save button
- **Error Display**: Red banner with error message
- **Field Updates**: Real-time form state updates
- **Form Validation**: Title validation before save
- **Navigation**: Auto-back after success
- **Task Refresh**: Refreshes dashboard list

---

## Navigation

### Routes

**File:** `lib/core/router/app_router.dart`

```dart
GoRoute(
  path: '/task/create',
  builder: (context, state) => const TaskFormScreen(),
),
GoRoute(
  path: '/task/edit',
  builder: (context, state) {
    final editingTask = state.extra;
    return TaskFormScreen(editingTask: editingTask);
  },
),
```

### Navigation Usage

```dart
// Create new task
context.push('/task/create');

// Edit existing task
context.push('/task/edit', extra: taskToEdit);

// Navigate back after save
Navigator.of(context).pop();
```

---

## Dashboard Integration

### Dashboard Updates

**File:** `lib/features/task/presentation/screens/Task_screen.dart`

FAB navigates to form:
```dart
FloatingActionButton(
  onPressed: () => context.push('/task/create'),
  child: const Icon(Icons.add),
),
```

### TaskCard Updates

**File:** `lib/features/task/presentation/widgets/task_card.dart`

Added edit button and priority chip:
```dart
// Edit button on card
onEdit: () => context.push('/task/edit', extra: task),

// Priority chip display
_buildPriorityChip(task.priority),
```

---

## Usage Examples

### Create New Task

```dart
// User taps FAB in dashboard
context.push('/task/create');

// Form loads empty
// User fills: Title="Buy milk", Priority=Medium, DueDate=Tomorrow
// Taps "Create Task"
// → Task created with syncStatus=unsynced
// → Auto-refresh dashboard
// → Navigate back
```

### Edit Existing Task

```dart
// User taps edit button on task card
context.push('/task/edit', extra: existingTask);

// Form loads with pre-filled data
// Title="Buy milk" (pre-filled)
// Priority=Medium (pre-filled)
// Description="" (if not set)
// User changes: Priority → High, DueDate → Next week
// Taps "Update Task"
// → Task updated with syncStatus=unsynced
// → Auto-refresh dashboard
// → Navigate back
```

---

## Validation Rules

| Field | Rule | Error Message |
|-------|------|---------------|
| Title | Required, 3+ chars | "Title must be at least 3 characters" |
| Description | Optional | None |
| Priority | Required | None (default: Medium) |
| Due Date | Optional future date | None |

---

## State Flow

```
Task Form Load (Create)
    ↓
TaskFormData(title: '', priority: medium, dueDate: null)
    ↓
User enters data
    ↓
updateTitle/Priority/DueDate() → State updates
    ↓
User taps Save
    ↓
Validation check
    ├─ ✅ Valid: setState isLoading=true
    │         createTask() / updateTask()
    │         Success: Clear form, navigate back
    │         Error: Show error message, isLoading=false
    └─ ❌ Invalid: Show error, don't save
```

---

## Error Handling

### Validation Errors

```dart
// Before save
if (!formData.isValid) {
  // Title too short
  state.error = 'Title must be at least 3 characters'
}
```

### Database Errors

```dart
try {
  await _createTaskUseCase(task);
} catch (e) {
  state.error = 'Failed to save task: ${e.toString()}';
  state.isLoading = false;
}
```

---

## Performance Optimizations

1. **Separate State**: Form state independent from task list
2. **Controlled Rebuild**: Only form watches form provider
3. **Lazy Updates**: State only updates on user action
4. **Efficient Serialization**: No unnecessary JSON conversions

---

## Constants

**File:** `lib/core/constants/string_constants.dart`

Form-related strings:
```dart
static const String editTask = 'Edit Task';
static const String createTaskForm = 'Create Task';
static const String taskTitle = 'Title';
static const String taskDescription = 'Description';
static const String taskPriority = 'Priority';
static const String lowPriority = 'Low';
static const String mediumPriority = 'Medium';
static const String highPriority = 'High';
static const String taskDueDate = 'Due Date';
static const String updateTask = 'Update Task';
static const String saveTask = 'Save Task';
```

---

## Testing Scenarios

### Test Case 1: Create Task with All Fields
1. Tap FAB
2. Enter: Title="Complete project", Description="Finish MVP", Priority=High, DueDate=Tomorrow
3. Tap Save
4. ✅ Task appears in dashboard with correct fields

### Test Case 2: Update Task Priority
1. Tap Edit on existing task
2. Change: Priority → Low
3. Tap Update
4. ✅ Task priority updated in list

### Test Case 3: Validation Error
1. Tap FAB
2. Enter: Title="AB" (too short)
3. Tap Save
4. ✅ Error message shown, form not submitted

### Test Case 4: Clear Due Date
1. Tap Edit on task with due date
2. Tap X on due date field
3. Tap Update
4. ✅ Due date removed from task

---

## Future Enhancements

- [ ] Task categories/tags
- [ ] Recurring tasks
- [ ] Task attachments
- [ ] Collaboration/sharing
- [ ] Due date reminders/notifications
- [ ] Task templates
- [ ] Subtasks support

---

**Last Updated:** March 20, 2026
**Syncora Version:** 0.2.0 (with Task Form)
