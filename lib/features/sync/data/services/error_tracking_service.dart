import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/sync_error_entity.dart' as error_entity;

/// Service for tracking and managing sync errors
class ErrorTrackingService {
  final List<error_entity.SyncError> _errors = [];
  static const int _maxTrackedErrors = 1000; // Keep last 1000 errors

  /// Log an error
  Future<String> logError({
    required String syncItemId,
    required String taskId,
    required String errorMessage,
    required String errorType,
    String? stackTrace,
    int? statusCode,
  }) async {
    const uuid = Uuid();
    final errorId = uuid.v4();

    final syncError = error_entity.SyncError(
      id: errorId,
      syncItemId: syncItemId,
      taskId: taskId,
      errorMessage: errorMessage,
      errorType: errorType,
      stackTrace: stackTrace,
      statusCode: statusCode,
      failureCount: 1,
      timestamp: DateTime.now(),
      isResolved: false,
    );

    _errors.add(syncError);
    _enforceMaxCapacity();

    if (kDebugMode) {
      print('[ErrorTracking] Error logged: $errorType - $errorMessage');
    }

    return errorId;
  }

  /// Get all errors
  List<error_entity.SyncError> getAll() => List.from(_errors);

  /// Get errors by type
  List<error_entity.SyncError> getByType(String errorType) {
    return _errors.where((e) => e.errorType == errorType).toList();
  }

  /// Get errors by task ID
  List<error_entity.SyncError> getByTaskId(String taskId) {
    return _errors.where((e) => e.taskId == taskId).toList();
  }

  /// Get unresolved errors
  List<error_entity.SyncError> getUnresolved() {
    return _errors.where((e) => !e.isResolved).toList();
  }

  /// Get errors in time range
  List<error_entity.SyncError> getInTimeRange({required Duration duration}) {
    final cutoff = DateTime.now().subtract(duration);
    return _errors.where((e) => e.timestamp.isAfter(cutoff)).toList();
  }

  /// Mark error as resolved
  Future<void> markResolved({
    required String errorId,
    required String resolution,
  }) async {
    final index = _errors.indexWhere((e) => e.id == errorId);
    if (index != -1) {
      _errors[index] = _errors[index].copyWith(
        isResolved: true,
        resolution: resolution,
      );
    }
  }

  /// Increment failure count for specific error
  Future<void> incrementFailureCount(String errorId) async {
    final index = _errors.indexWhere((e) => e.id == errorId);
    if (index != -1) {
      final current = _errors[index];
      _errors[index] = current.copyWith(failureCount: current.failureCount + 1);
    }
  }

  /// Get error statistics
  ErrorStatistics getStatistics() {
    final total = _errors.length;
    final unresolved = _errors.where((e) => !e.isResolved).length;
    final byType = <String, int>{};

    for (final error in _errors) {
      byType[error.errorType] = (byType[error.errorType] ?? 0) + 1;
    }

    final topFailingTasks = <String, int>{};
    for (final error in _errors) {
      topFailingTasks[error.taskId] = (topFailingTasks[error.taskId] ?? 0) + 1;
    }

    final sortedTasks = topFailingTasks.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ErrorStatistics(
      totalErrors: total,
      unresolvedErrors: unresolved,
      errorsByType: byType,
      topFailingTasks: Map.fromEntries(sortedTasks.take(10)), // Top 10 tasks
    );
  }

  /// Clear old errors (keep last N)
  void _enforceMaxCapacity() {
    if (_errors.length > _maxTrackedErrors) {
      _errors.removeRange(0, _errors.length - _maxTrackedErrors);
    }
  }

  /// Clear all errors
  Future<void> clearAll() async {
    _errors.clear();
  }

  /// Clear resolved errors
  Future<void> clearResolved() async {
    _errors.removeWhere((e) => e.isResolved);
  }
}

/// Error statistics data class
class ErrorStatistics {
  final int totalErrors;
  final int unresolvedErrors;
  final Map<String, int> errorsByType;
  final Map<String, int> topFailingTasks;

  ErrorStatistics({
    required this.totalErrors,
    required this.unresolvedErrors,
    required this.errorsByType,
    required this.topFailingTasks,
  });

  int get resolvedCount => totalErrors - unresolvedErrors;
  double get resolutionRate =>
      totalErrors == 0 ? 0.0 : (resolvedCount / totalErrors) * 100;
}
