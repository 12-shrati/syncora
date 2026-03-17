import '../../../../core/services/database_service.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../models/task_model.dart';

class LocalTaskDataSource implements TaskRepository {
  @override
  Future<List<Task>> getTasks() async {
    try {
      final box = DatabaseService.getTasksBox();
      final tasksList = <Task>[];

      for (var i = 0; i < box.length; i++) {
        final taskMap = box.getAt(i);
        if (taskMap is Map<dynamic, dynamic>) {
          final map = Map<String, dynamic>.from(taskMap);
          tasksList.add(TaskModel.fromHiveMap(map));
        }
      }

      // Sort by creation date (newest first)
      tasksList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return tasksList;
    } catch (e) {
      throw LocalDataSourceException('Failed to fetch tasks: $e');
    }
  }

  @override
  Future<Task?> getTaskById(String id) async {
    try {
      final box = DatabaseService.getTasksBox();

      for (var i = 0; i < box.length; i++) {
        final taskMap = box.getAt(i);
        if (taskMap is Map<dynamic, dynamic>) {
          final map = Map<String, dynamic>.from(taskMap);
          if (map['id'] == id) {
            return TaskModel.fromHiveMap(map);
          }
        }
      }
      return null;
    } catch (e) {
      throw LocalDataSourceException('Failed to fetch task: $e');
    }
  }

  @override
  Future<void> createTask(Task task) async {
    try {
      final box = DatabaseService.getTasksBox();
      final taskModel = TaskModel.fromEntity(task);
      await box.add(taskModel.toHiveMap());
    } catch (e) {
      throw LocalDataSourceException('Failed to create task: $e');
    }
  }

  @override
  Future<void> updateTask(Task task) async {
    try {
      final box = DatabaseService.getTasksBox();
      final taskModel = TaskModel.fromEntity(task);

      // Find and update the task
      for (var i = 0; i < box.length; i++) {
        final taskMap = box.getAt(i);
        if (taskMap is Map<dynamic, dynamic>) {
          final map = Map<String, dynamic>.from(taskMap);
          if (map['id'] == task.id) {
            await box.putAt(i, taskModel.toHiveMap());
            return;
          }
        }
      }

      // If not found, add as new
      await box.add(taskModel.toHiveMap());
    } catch (e) {
      throw LocalDataSourceException('Failed to update task: $e');
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      final box = DatabaseService.getTasksBox();

      for (var i = 0; i < box.length; i++) {
        final taskMap = box.getAt(i);
        if (taskMap is Map<dynamic, dynamic>) {
          final map = Map<String, dynamic>.from(taskMap);
          if (map['id'] == id) {
            await box.deleteAt(i);
            return;
          }
        }
      }
    } catch (e) {
      throw LocalDataSourceException('Failed to delete task: $e');
    }
  }

  @override
  Future<void> clearAllTasks() async {
    try {
      final box = DatabaseService.getTasksBox();
      await box.clear();
    } catch (e) {
      throw LocalDataSourceException('Failed to clear tasks: $e');
    }
  }
}

class LocalDataSourceException implements Exception {
  final String message;

  LocalDataSourceException(this.message);

  @override
  String toString() => message;
}
