import '../../domain/entities/sync_log.dart';

/// JSON-serializable model for SyncLog persistence
class SyncLogModel {
  final String id;
  final String syncItemId;
  final String taskId;
  final String operation;
  final String status;
  final String? errorMessage;
  final int duration;
  final int? statusCode;
  final String timestamp; // ISO 8601 string
  final int retryAttempt;
  final int maxRetries;

  SyncLogModel({
    required this.id,
    required this.syncItemId,
    required this.taskId,
    required this.operation,
    required this.status,
    this.errorMessage,
    required this.duration,
    this.statusCode,
    required this.timestamp,
    this.retryAttempt = 0,
    this.maxRetries = 3,
  });

  /// Convert to domain entity
  SyncLog toEntity() {
    return SyncLog(
      id: id,
      syncItemId: syncItemId,
      taskId: taskId,
      operation: operation,
      status: status,
      errorMessage: errorMessage,
      duration: duration,
      statusCode: statusCode,
      timestamp: DateTime.parse(timestamp),
      retryAttempt: retryAttempt,
      maxRetries: maxRetries,
    );
  }

  /// Create from domain entity
  factory SyncLogModel.fromEntity(SyncLog entity) {
    return SyncLogModel(
      id: entity.id,
      syncItemId: entity.syncItemId,
      taskId: entity.taskId,
      operation: entity.operation,
      status: entity.status,
      errorMessage: entity.errorMessage,
      duration: entity.duration,
      statusCode: entity.statusCode,
      timestamp: entity.timestamp.toIso8601String(),
      retryAttempt: entity.retryAttempt,
      maxRetries: entity.maxRetries,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'syncItemId': syncItemId,
      'taskId': taskId,
      'operation': operation,
      'status': status,
      'errorMessage': errorMessage,
      'duration': duration,
      'statusCode': statusCode,
      'timestamp': timestamp,
      'retryAttempt': retryAttempt,
      'maxRetries': maxRetries,
    };
  }

  /// Create from JSON
  factory SyncLogModel.fromJson(Map<String, dynamic> json) {
    return SyncLogModel(
      id: json['id'] as String,
      syncItemId: json['syncItemId'] as String,
      taskId: json['taskId'] as String,
      operation: json['operation'] as String,
      status: json['status'] as String,
      errorMessage: json['errorMessage'] as String?,
      duration: json['duration'] as int,
      statusCode: json['statusCode'] as int?,
      timestamp: json['timestamp'] as String,
      retryAttempt: json['retryAttempt'] as int? ?? 0,
      maxRetries: json['maxRetries'] as int? ?? 3,
    );
  }
}
