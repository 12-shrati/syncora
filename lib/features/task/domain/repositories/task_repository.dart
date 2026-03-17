import '../../domain/entities/task.dart';

abstract class TaskRepository {
  /// Get all tasks
  Future<List<Task>> getTasks();

  /// Get task by ID
  Future<Task?> getTaskById(String id);

  /// Create new task
  Future<void> createTask(Task task);

  /// Update task
  Future<void> updateTask(Task task);

  /// Delete task
  Future<void> deleteTask(String id);

  /// Clear all tasks
  Future<void> clearAllTasks();
}
