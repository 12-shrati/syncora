/// Sync error entity for tracking error information
class SyncError {
  final String id;
  final String syncItemId;
  final String taskId;
  final String errorMessage;
  final String errorType; // network, timeout, validation, server, unknown
  final String? stackTrace;
  final int? statusCode;
  final int failureCount; // how many times this item has failed
  final DateTime timestamp;
  final bool isResolved;
  final String? resolution; // how it was resolved

  const SyncError({
    required this.id,
    required this.syncItemId,
    required this.taskId,
    required this.errorMessage,
    required this.errorType,
    this.stackTrace,
    this.statusCode,
    this.failureCount = 1,
    required this.timestamp,
    this.isResolved = false,
    this.resolution,
  });

  SyncError copyWith({
    String? id,
    String? syncItemId,
    String? taskId,
    String? errorMessage,
    String? errorType,
    String? stackTrace,
    int? statusCode,
    int? failureCount,
    DateTime? timestamp,
    bool? isResolved,
    String? resolution,
  }) {
    return SyncError(
      id: id ?? this.id,
      syncItemId: syncItemId ?? this.syncItemId,
      taskId: taskId ?? this.taskId,
      errorMessage: errorMessage ?? this.errorMessage,
      errorType: errorType ?? this.errorType,
      stackTrace: stackTrace ?? this.stackTrace,
      statusCode: statusCode ?? this.statusCode,
      failureCount: failureCount ?? this.failureCount,
      timestamp: timestamp ?? this.timestamp,
      isResolved: isResolved ?? this.isResolved,
      resolution: resolution ?? this.resolution,
    );
  }

  @override
  String toString() {
    return 'SyncError(errorType: $errorType, taskId: $taskId, statusCode: $statusCode, timestamp: $timestamp)';
  }
}
