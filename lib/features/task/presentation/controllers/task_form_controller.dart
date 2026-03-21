import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/task.dart';
import '../../domain/usecases/task_usecases.dart';
import '../states/task_form_state.dart';

class TaskFormController extends StateNotifier<TaskFormState> {
  final CreateTaskUseCase _createTaskUseCase;
  final UpdateTaskUseCase _updateTaskUseCase;

  TaskFormController({
    required CreateTaskUseCase createTaskUseCase,
    required UpdateTaskUseCase updateTaskUseCase,
    Task? editingTask,
  }) : _createTaskUseCase = createTaskUseCase,
       _updateTaskUseCase = updateTaskUseCase,
       super(
         TaskFormData(
           title: editingTask?.title ?? '',
           description: editingTask?.description,
           priority: editingTask?.priority ?? TaskPriority.medium,
           dueDate: editingTask?.dueDate,
           editingTask: editingTask,
         ),
       );

  /// Update title
  void updateTitle(String title) {
    final current = state as TaskFormData;
    state = current.copyWith(title: title, error: null);
  }

  /// Update description
  void updateDescription(String? description) {
    final current = state as TaskFormData;
    state = current.copyWith(description: description, error: null);
  }

  /// Update priority
  void updatePriority(TaskPriority priority) {
    final current = state as TaskFormData;
    state = current.copyWith(priority: priority, error: null);
  }

  /// Update due date
  void updateDueDate(DateTime? dueDate) {
    final current = state as TaskFormData;
    state = current.copyWith(dueDate: dueDate, error: null);
  }

  /// Save task (create or update)
  Future<void> saveTask() async {
    final current = state as TaskFormData;

    // Validate
    if (!current.isValid) {
      state = current.copyWith(error: 'Title must be at least 3 characters');
      return;
    }

    try {
      state = current.copyWith(isLoading: true, error: null);

      if (current.editingTask != null) {
        // Update existing task
        final updatedTask = current.editingTask!.copyWith(
          title: current.title,
          description: current.description,
          priority: current.priority,
          dueDate: current.dueDate,
          updatedAt: DateTime.now(),
          syncStatus: SyncStatus.unsynced, // Mark for sync
        );
        await _updateTaskUseCase(updatedTask);
      } else {
        // Create new task
        final task = Task(
          id: const Uuid().v4(),
          title: current.title,
          description: current.description,
          priority: current.priority,
          dueDate: current.dueDate,
          status: TaskStatus.pending,
          syncStatus: SyncStatus.unsynced,
          createdAt: DateTime.now(),
        );
        await _createTaskUseCase(task);
      }

      // Success - clear form
      state = TaskFormData(editingTask: null, isLoading: false);
    } catch (e) {
      state = current.copyWith(
        error: 'Failed to save task: ${e.toString()}',
        isLoading: false,
      );
    }
  }

  /// Clear form
  void clearForm() {
    state = const TaskFormData();
  }
}
