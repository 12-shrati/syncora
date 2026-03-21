import 'package:flutter/foundation.dart';

enum SyncItemType { create, update, delete }

enum SyncItemStatus { pending, syncing, failed, success }

@immutable
class SyncQueueItem {
  final String id;
  final String taskId;
  final SyncItemType type;
  final SyncItemStatus status;
  final String? errorMessage;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final int retryCount;
  final Map<String, dynamic>? taskData;

  const SyncQueueItem({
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

  SyncQueueItem copyWith({
    String? id,
    String? taskId,
    SyncItemType? type,
    SyncItemStatus? status,
    String? errorMessage,
    DateTime? createdAt,
    DateTime? lastAttemptAt,
    int? retryCount,
    Map<String, dynamic>? taskData,
  }) {
    return SyncQueueItem(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      type: type ?? this.type,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      createdAt: createdAt ?? this.createdAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      retryCount: retryCount ?? this.retryCount,
      taskData: taskData ?? this.taskData,
    );
  }
}
