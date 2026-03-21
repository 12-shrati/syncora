import 'package:flutter/foundation.dart';
import '../../domain/entities/sync_queue_item.dart';

@immutable
abstract class SyncState {
  const SyncState();
}

class SyncInitial extends SyncState {
  const SyncInitial();
}

class SyncLoading extends SyncState {
  const SyncLoading();
}

class SyncQueueLoaded extends SyncState {
  final List<SyncQueueItem> queueItems;
  final int pendingCount;
  final int syncingCount;
  final int failedCount;
  final int successCount;

  const SyncQueueLoaded({
    required this.queueItems,
    required this.pendingCount,
    required this.syncingCount,
    required this.failedCount,
    required this.successCount,
  });

  int get totalCount => queueItems.length;

  SyncQueueLoaded copyWith({
    List<SyncQueueItem>? queueItems,
    int? pendingCount,
    int? syncingCount,
    int? failedCount,
    int? successCount,
  }) {
    return SyncQueueLoaded(
      queueItems: queueItems ?? this.queueItems,
      pendingCount: pendingCount ?? this.pendingCount,
      syncingCount: syncingCount ?? this.syncingCount,
      failedCount: failedCount ?? this.failedCount,
      successCount: successCount ?? this.successCount,
    );
  }
}

class SyncError extends SyncState {
  final String message;

  const SyncError(this.message);
}

class SyncSuccess extends SyncState {
  final String message;

  const SyncSuccess(this.message);
}

class SyncSyncing extends SyncState {
  final int currentIndex;
  final int totalItems;
  final String? currentTaskId;

  const SyncSyncing({
    required this.currentIndex,
    required this.totalItems,
    this.currentTaskId,
  });

  double get progress => totalItems > 0 ? currentIndex / totalItems : 0;
}
