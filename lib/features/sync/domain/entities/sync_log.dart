/// Sync log entry tracking sync operations
class SyncLog {
  final String id;
  final String syncItemId;
  final String taskId;
  final String operation; // create, update, delete
  final String status; // pending, syncing, success, failed
  final String? errorMessage;
  final int duration; // milliseconds
  final int? statusCode; // HTTP status code
  final DateTime timestamp;
  final int retryAttempt;
  final int maxRetries;

  const SyncLog({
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

  SyncLog copyWith({
    String? id,
    String? syncItemId,
    String? taskId,
    String? operation,
    String? status,
    String? errorMessage,
    int? duration,
    int? statusCode,
    DateTime? timestamp,
    int? retryAttempt,
    int? maxRetries,
  }) {
    return SyncLog(
      id: id ?? this.id,
      syncItemId: syncItemId ?? this.syncItemId,
      taskId: taskId ?? this.taskId,
      operation: operation ?? this.operation,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      duration: duration ?? this.duration,
      statusCode: statusCode ?? this.statusCode,
      timestamp: timestamp ?? this.timestamp,
      retryAttempt: retryAttempt ?? this.retryAttempt,
      maxRetries: maxRetries ?? this.maxRetries,
    );
  }

  @override
  String toString() {
    return 'SyncLog(id: $id, operation: $operation, status: $status, duration: ${duration}ms, timestamp: $timestamp)';
  }
}
