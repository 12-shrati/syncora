import '../../domain/entities/sync_queue_item.dart';

/// JSON-serializable model for SyncQueueItem
/// Used for local persistence with Hive or shared_preferences
class SyncQueueItemModel {
  final String id;
  final String taskId;
  final String type;
  final String status;
  final String? errorMessage;
  final String createdAt;
  final String? lastAttemptAt;
  final int retryCount;
  final Map<String, dynamic>? taskData;

  SyncQueueItemModel({
    required this.id,
    required this.taskId,
    required this.type,
    required this.status,
    this.errorMessage,
    required this.createdAt,
    this.lastAttemptAt,
    this.retryCount = 0,
    this.taskData,
  });

  /// Convert to domain entity
  SyncQueueItem toEntity() {
    return SyncQueueItem(
      id: id,
      taskId: taskId,
      type: _parseType(type),
      status: _parseStatus(status),
      errorMessage: errorMessage,
      createdAt: DateTime.parse(createdAt),
      lastAttemptAt: lastAttemptAt != null
          ? DateTime.parse(lastAttemptAt!)
          : null,
      retryCount: retryCount,
      taskData: taskData,
    );
  }

  /// Create from domain entity
  factory SyncQueueItemModel.fromEntity(SyncQueueItem entity) {
    return SyncQueueItemModel(
      id: entity.id,
      taskId: entity.taskId,
      type: entity.type.toString().split('.').last,
      status: entity.status.toString().split('.').last,
      errorMessage: entity.errorMessage,
      createdAt: entity.createdAt.toIso8601String(),
      lastAttemptAt: entity.lastAttemptAt?.toIso8601String(),
      retryCount: entity.retryCount,
      taskData: entity.taskData,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'taskId': taskId,
      'type': type,
      'status': status,
      'errorMessage': errorMessage,
      'createdAt': createdAt,
      'lastAttemptAt': lastAttemptAt,
      'retryCount': retryCount,
      'taskData': taskData,
    };
  }

  /// Create from JSON
  factory SyncQueueItemModel.fromJson(Map<String, dynamic> json) {
    return SyncQueueItemModel(
      id: json['id'] as String,
      taskId: json['taskId'] as String,
      type: json['type'] as String,
      status: json['status'] as String,
      errorMessage: json['errorMessage'] as String?,
      createdAt: json['createdAt'] as String,
      lastAttemptAt: json['lastAttemptAt'] as String?,
      retryCount: json['retryCount'] as int? ?? 0,
      taskData: json['taskData'] as Map<String, dynamic>?,
    );
  }

  static SyncItemType _parseType(String type) {
    return switch (type) {
      'create' => SyncItemType.create,
      'update' => SyncItemType.update,
      'delete' => SyncItemType.delete,
      _ => SyncItemType.create,
    };
  }

  static SyncItemStatus _parseStatus(String status) {
    return switch (status) {
      'pending' => SyncItemStatus.pending,
      'syncing' => SyncItemStatus.syncing,
      'failed' => SyncItemStatus.failed,
      'success' => SyncItemStatus.success,
      _ => SyncItemStatus.pending,
    };
  }
}
