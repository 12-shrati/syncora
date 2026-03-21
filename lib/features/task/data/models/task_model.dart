import '../../domain/entities/task.dart';

class TaskModel extends Task {
  TaskModel({
    required super.id,
    required super.title,
    super.description,
    super.status = TaskStatus.pending,
    super.syncStatus = SyncStatus.unsynced,
    super.priority = TaskPriority.medium,
    super.dueDate,
    required super.createdAt,
    super.updatedAt,
    super.completedAt,
  });

  /// Convert Task to TaskModel
  factory TaskModel.fromEntity(Task task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      status: task.status,
      syncStatus: task.syncStatus,
      priority: task.priority,
      dueDate: task.dueDate,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
      completedAt: task.completedAt,
    );
  }

  /// Convert JSON to TaskModel
  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      status: TaskStatus.values[json['status'] as int? ?? 0],
      syncStatus: SyncStatus.values[json['syncStatus'] as int? ?? 3],
      priority: TaskPriority.values[json['priority'] as int? ?? 1],
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }

  /// Convert TaskModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status.index,
      'syncStatus': syncStatus.index,
      'priority': priority.index,
      'dueDate': dueDate?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  /// Convert TaskModel to Map for Hive storage
  Map<String, dynamic> toHiveMap() => toJson();

  /// Create TaskModel from Hive map
  factory TaskModel.fromHiveMap(Map<String, dynamic> map) {
    return TaskModel.fromJson(map);
  }
}
