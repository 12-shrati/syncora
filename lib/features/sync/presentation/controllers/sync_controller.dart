import 'package:riverpod/riverpod.dart';
import 'package:uuid/uuid.dart';
import '../states/sync_state.dart';
import '../../domain/entities/sync_queue_item.dart';
import '../../data/repositories/sync_queue_repository.dart';
import '../../data/services/background_sync_service.dart';

class SyncController extends StateNotifier<SyncState> {
  final SyncQueueRepository _repository;
  late BackgroundSyncService _backgroundSyncService;
  bool _initialized = false;

  SyncController({required SyncQueueRepository repository})
    : _repository = repository,
      super(const SyncInitial());

  /// Initialize the sync controller and background service
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    state = const SyncLoading();
    try {
      // Load queue from Hive
      await loadQueue();

      // Initialize background sync service
      _backgroundSyncService = BackgroundSyncService(
        repository: _repository,
        onItemSynced: (item) {
          _notifyQueueUpdated();
        },
        onItemFailed: (item, message) {
          _notifyQueueUpdated();
        },
        onQueueUpdated: (queue) {
          _notifyQueueUpdated();
        },
      );

      await _backgroundSyncService.initialize();
    } catch (e) {
      state = SyncError('Failed to initialize sync: $e');
    }
  }

  /// Load queue from Hive storage
  Future<void> loadQueue() async {
    state = const SyncLoading();
    try {
      await _repository.init();
      await _updateLoadedState();
    } catch (e) {
      state = SyncError('Failed to load sync queue: $e');
    }
  }

  /// Add item to queue
  Future<void> addToQueue({
    required String taskId,
    required SyncItemType type,
    Map<String, dynamic>? taskData,
  }) async {
    const uuid = Uuid();
    final item = SyncQueueItem(
      id: uuid.v4(),
      taskId: taskId,
      type: type,
      status: SyncItemStatus.pending,
      createdAt: DateTime.now(),
      retryCount: 0,
      taskData: taskData,
    );
    await _repository.add(item);
    await _updateLoadedState();

    // Trigger sync if online
    if (_isInitialized && _backgroundSyncService.isOnline) {
      await _backgroundSyncService.retryItem(item.id);
    }
  }

  /// Trigger manual sync
  Future<void> triggerSync() async {
    if (!_isInitialized) {
      state = const SyncError('Sync service not initialized');
      return;
    }

    if (!_backgroundSyncService.isOnline) {
      state = const SyncError('Device is offline. Cannot sync now.');
      return;
    }

    // Get pending and failed items
    final pendingItems = await _repository.getPending();
    final failedItems = await _repository.getFailed();
    final itemsToSync = [...pendingItems, ...failedItems];

    if (itemsToSync.isEmpty) {
      state = const SyncSuccess('No items to sync');
      return;
    }

    // Sync service will handle the actual processing
    await _updateLoadedState();
  }

  /// Retry a specific failed item
  Future<void> retryItem(String itemId) async {
    if (_isInitialized) {
      await _backgroundSyncService.retryItem(itemId);
    }
    await _updateLoadedState();
  }

  /// Remove item from queue
  Future<void> removeFromQueue(String itemId) async {
    await _repository.remove(itemId);
    await _updateLoadedState();
  }

  /// Clear all success items
  Future<void> clearSuccessItems() async {
    final allItems = await _repository.getAll();
    final successItems = allItems
        .where((item) => item.status == SyncItemStatus.success)
        .toList();

    for (final item in successItems) {
      await _repository.remove(item.id);
    }
    await _updateLoadedState();
  }

  /// Clear entire queue
  Future<void> clearQueue() async {
    await _repository.clear();
    state = const SyncQueueLoaded(
      queueItems: [],
      pendingCount: 0,
      syncingCount: 0,
      failedCount: 0,
      successCount: 0,
    );
  }

  /// Update loaded state from repository
  Future<void> _updateLoadedState() async {
    try {
      final queueItems = await _repository.getAll();
      final pendingCount = queueItems
          .where((item) => item.status == SyncItemStatus.pending)
          .length;
      final syncingCount = queueItems
          .where((item) => item.status == SyncItemStatus.syncing)
          .length;
      final failedCount = queueItems
          .where((item) => item.status == SyncItemStatus.failed)
          .length;
      final successCount = queueItems
          .where((item) => item.status == SyncItemStatus.success)
          .length;

      state = SyncQueueLoaded(
        queueItems: queueItems,
        pendingCount: pendingCount,
        syncingCount: syncingCount,
        failedCount: failedCount,
        successCount: successCount,
      );
    } catch (e) {
      state = SyncError('Failed to update queue state: $e');
    }
  }

  /// Notify about queue updates
  void _notifyQueueUpdated() {
    _updateLoadedState();
  }

  /// Check if initialized
  bool get _isInitialized => _initialized;

  /// Get connectivity status
  bool get isOnline => _isInitialized ? _backgroundSyncService.isOnline : false;
}
