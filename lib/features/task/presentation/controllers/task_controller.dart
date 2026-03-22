import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/task.dart';
import '../../domain/usecases/task_usecases.dart';
import '../states/task_state.dart';
import '../.././../../features/sync/domain/entities/sync_queue_item.dart';

class TaskController extends StateNotifier<TaskState> {
  final GetTasksUseCase _getTasksUseCase;
  final CreateTaskUseCase _createTaskUseCase;
  final UpdateTaskUseCase _updateTaskUseCase;
  final DeleteTaskUseCase _deleteTaskUseCase;

  // Optional callback to notify sync queue
  Function(String taskId, SyncItemType type)? _onTaskModified;

  TaskController({
    required GetTasksUseCase getTasksUseCase,
    required CreateTaskUseCase createTaskUseCase,
    required UpdateTaskUseCase updateTaskUseCase,
    required DeleteTaskUseCase deleteTaskUseCase,
  }) : _getTasksUseCase = getTasksUseCase,
       _createTaskUseCase = createTaskUseCase,
       _updateTaskUseCase = updateTaskUseCase,
       _deleteTaskUseCase = deleteTaskUseCase,
       super(const TaskLoading());

  /// Set callback for sync notifications
  void setSyncCallback(Function(String taskId, SyncItemType type) callback) {
    _onTaskModified = callback;
  }

  /// Fetch all tasks
  Future<void> fetchTasks() async {
    try {
      state = const TaskLoading();
      final tasks = await _getTasksUseCase();
      state = TaskData(tasks);
    } catch (e) {
      state = TaskError('Failed to fetch tasks: $e');
    }
  }

  /// Create new task
  Future<void> createTask(String title, {String? description}) async {
    try {
      final uuid = Uuid();
      final task = Task(
        id: uuid.v4(),
        title: title,
        description: description,
        status: TaskStatus.pending,
        syncStatus: SyncStatus.unsynced,
        createdAt: DateTime.now(),
      );

      await _createTaskUseCase(task);

      // Notify sync queue
      _onTaskModified?.call(task.id, SyncItemType.create);

      // Refresh tasks
      await fetchTasks();
    } catch (e) {
      state = TaskError('Failed to create task: $e');
    }
  }

  /// Update task status
  Future<void> updateTaskStatus(String taskId, TaskStatus status) async {
    try {
      final currentState = state;
      if (currentState is TaskData) {
        final task = currentState.tasks.firstWhere((t) => t.id == taskId);
        final updatedTask = task.copyWith(
          status: status,
          updatedAt: DateTime.now(),
          completedAt: status == TaskStatus.completed ? DateTime.now() : null,
        );

        await _updateTaskUseCase(updatedTask);

        // Notify sync queue
        _onTaskModified?.call(taskId, SyncItemType.update);

        await fetchTasks();
      }
    } catch (e) {
      state = TaskError('Failed to update task: $e');
    }
  }

  /// Update full task (title, description, priority, dueDate)
  Future<void> updateTask(Task updatedTask) async {
    try {
      await _updateTaskUseCase(updatedTask);

      // Notify sync queue
      _onTaskModified?.call(updatedTask.id, SyncItemType.update);

      await fetchTasks();
    } catch (e) {
      state = TaskError('Failed to update task: $e');
    }
  }

  /// Update task sync status
  Future<void> updateTaskSyncStatus(
    String taskId,
    SyncStatus syncStatus,
  ) async {
    try {
      final currentState = state;
      if (currentState is TaskData) {
        final task = currentState.tasks.firstWhere((t) => t.id == taskId);
        final updatedTask = task.copyWith(
          syncStatus: syncStatus,
          updatedAt: DateTime.now(),
        );

        await _updateTaskUseCase(updatedTask);
        await fetchTasks();
      }
    } catch (e) {
      state = TaskError('Failed to update sync status: $e');
    }
  }

  /// Delete task
  Future<void> deleteTask(String taskId) async {
    try {
      await _deleteTaskUseCase(taskId);

      // Notify sync queue
      _onTaskModified?.call(taskId, SyncItemType.delete);

      await fetchTasks();
    } catch (e) {
      state = TaskError('Failed to delete task: $e');
    }
  }
}
