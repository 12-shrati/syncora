import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/task.dart';
import '../../domain/usecases/task_usecases.dart';
import '../states/task_form_state.dart';
import '../controllers/task_controller.dart';

class TaskFormController extends StateNotifier<TaskFormState> {
  final CreateTaskUseCase _createTaskUseCase;
  final UpdateTaskUseCase _updateTaskUseCase;
  final TaskController? _taskController;

  TaskFormController({
    required CreateTaskUseCase createTaskUseCase,
    required UpdateTaskUseCase updateTaskUseCase,
    TaskController? taskController,
    Task? editingTask,
  }) : _createTaskUseCase = createTaskUseCase,
       _updateTaskUseCase = updateTaskUseCase,
       _taskController = taskController,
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
  Future<bool> saveTask() async {
    final current = state as TaskFormData;

    // No client-side validation here - handled in UI with dialogs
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

        if (_taskController != null) {
          await _taskController.updateTask(updatedTask);
        } else {
          await _updateTaskUseCase(updatedTask);
        }
      } else {
        // Create new task
        if (_taskController != null) {
          await _taskController.createTask(
            current.title,
            description: current.description,
          );
        } else {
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
      }

      // Success - clear form
      state = TaskFormData(editingTask: null, isLoading: false);
      return true;
    } catch (e) {
      state = current.copyWith(
        error: 'Failed to save task: ${e.toString()}',
        isLoading: false,
      );
      return false;
    }
  }

  /// Clear form
  void clearForm() {
    state = const TaskFormData();
  }
}
