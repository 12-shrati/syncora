enum TaskStatus { pending, inProgress, completed }

enum SyncStatus { synced, syncing, failed, unsynced }

enum TaskPriority { low, medium, high }

class Task {
  final String id;
  final String title;
  final String? description;
  final TaskStatus status;
  final SyncStatus syncStatus;
  final TaskPriority priority;
  final DateTime? dueDate;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;

  Task({
    required this.id,
    required this.title,
    this.description,
    this.status = TaskStatus.pending,
    this.syncStatus = SyncStatus.unsynced,
    this.priority = TaskPriority.medium,
    this.dueDate,
    required this.createdAt,
    this.updatedAt,
    this.completedAt,
  });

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
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      syncStatus: syncStatus ?? this.syncStatus,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Task &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          status == other.status &&
          syncStatus == other.syncStatus &&
          priority == other.priority &&
          dueDate == other.dueDate;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      status.hashCode ^
      syncStatus.hashCode ^
      priority.hashCode ^
      dueDate.hashCode;
}
