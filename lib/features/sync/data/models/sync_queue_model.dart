import '../../domain/entities/sync_queue_item.dart';

class SyncQueueModel {
  final String id;
  final String taskId;
  final SyncItemType type;
  final SyncItemStatus status;
  final String? errorMessage;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final int retryCount;

  const SyncQueueModel({
    required this.id,
    required this.taskId,
    required this.type,
    required this.status,
    this.errorMessage,
    required this.createdAt,
    this.lastAttemptAt,
    this.retryCount = 0,
  });

  factory SyncQueueModel.fromJson(Map<String, dynamic> json) {
    return SyncQueueModel(
      id: json['id'] as String,
      taskId: json['taskId'] as String,
      type: _parseType(json['type'] as String),
      status: _parseStatus(json['status'] as String),
      errorMessage: json['errorMessage'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lastAttemptAt: json['lastAttemptAt'] != null
          ? DateTime.parse(json['lastAttemptAt'] as String)
          : null,
      retryCount: json['retryCount'] as int? ?? 0,
    );
  }

  factory SyncQueueModel.fromEntity(SyncQueueItem item) {
    return SyncQueueModel(
      id: item.id,
      taskId: item.taskId,
      type: item.type,
      status: item.status,
      errorMessage: item.errorMessage,
      createdAt: item.createdAt,
      lastAttemptAt: item.lastAttemptAt,
      retryCount: item.retryCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'taskId': taskId,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'errorMessage': errorMessage,
      'createdAt': createdAt.toIso8601String(),
      'lastAttemptAt': lastAttemptAt?.toIso8601String(),
      'retryCount': retryCount,
    };
  }

  Map<String, dynamic> toHiveMap() {
    return {
      'id': id,
      'taskId': taskId,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'errorMessage': errorMessage,
      'createdAt': createdAt.toIso8601String(),
      'lastAttemptAt': lastAttemptAt?.toIso8601String(),
      'retryCount': retryCount,
    };
  }

  factory SyncQueueModel.fromHiveMap(Map<String, dynamic> map) {
    return SyncQueueModel(
      id: map['id'] as String,
      taskId: map['taskId'] as String,
      type: _parseType(map['type'] as String),
      status: _parseStatus(map['status'] as String),
      errorMessage: map['errorMessage'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      lastAttemptAt: map['lastAttemptAt'] != null
          ? DateTime.parse(map['lastAttemptAt'] as String)
          : null,
      retryCount: map['retryCount'] as int? ?? 0,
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

  // Convert to entity
  SyncQueueItem toEntity() {
    return SyncQueueItem(
      id: id,
      taskId: taskId,
      type: type,
      status: status,
      errorMessage: errorMessage,
      createdAt: createdAt,
      lastAttemptAt: lastAttemptAt,
      retryCount: retryCount,
    );
  }
}
