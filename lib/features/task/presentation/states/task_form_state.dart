import '../../domain/entities/task.dart';

/// Form state for task creation/editing
abstract class TaskFormState {
  const TaskFormState();

  T when<T>({
    required T Function(TaskFormData data) form,
    required T Function() loading,
    required T Function(String message) error,
  });
}

/// Form with data
class TaskFormData extends TaskFormState {
  final String title;
  final String? description;
  final TaskPriority priority;
  final DateTime? dueDate;
  final bool isLoading;
  final String? error;
  final Task? editingTask; // null if creating new, otherwise editing

  const TaskFormData({
    this.title = '',
    this.description,
    this.priority = TaskPriority.medium,
    this.dueDate,
    this.isLoading = false,
    this.error,
    this.editingTask,
  });

  /// Check if form is valid
  bool get isValid => title.isNotEmpty && title.length >= 3;

  /// Check if form data has changed from original task (for edit mode)
  bool get hasChanges {
    if (editingTask == null) return true; // Always allow create mode

    return title != editingTask!.title ||
        description != editingTask!.description ||
        priority != editingTask!.priority ||
        dueDate != editingTask!.dueDate;
  }

  /// Copy with modifications
  TaskFormData copyWith({
    String? title,
    String? description,
    TaskPriority? priority,
    DateTime? dueDate,
    bool? isLoading,
    String? error,
    Task? editingTask,
  }) {
    return TaskFormData(
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      editingTask: editingTask ?? this.editingTask,
    );
  }

  @override
  T when<T>({
    required T Function(TaskFormData data) form,
    required T Function() loading,
    required T Function(String message) error,
  }) {
    if (isLoading) return loading();
    if (this.error != null) return error(this.error!);
    return form(this);
  }
}

/// Loading state
class TaskFormLoading extends TaskFormState {
  const TaskFormLoading();

  @override
  T when<T>({
    required T Function(TaskFormData data) form,
    required T Function() loading,
    required T Function(String message) error,
  }) {
    return loading();
  }
}

/// Error state
class TaskFormError extends TaskFormState {
  final String message;

  const TaskFormError(this.message);

  @override
  T when<T>({
    required T Function(TaskFormData data) form,
    required T Function() loading,
    required T Function(String message) error,
  }) {
    return error(message);
  }
}
