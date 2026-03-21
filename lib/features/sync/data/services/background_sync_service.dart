import 'package:connectivity_plus/connectivity_plus.dart';
import '../../domain/entities/sync_queue_item.dart';
import '../repositories/sync_queue_repository.dart';

class BackgroundSyncService {
  final SyncQueueRepository _repository;
  final Function(SyncQueueItem) onItemSynced;
  final Function(SyncQueueItem, String) onItemFailed;
  final Function(List<SyncQueueItem>) onQueueUpdated;

  late Connectivity _connectivity;
  ConnectivityResult _currentConnectivity = ConnectivityResult.none;
  bool _isSyncing = false;

  static const int _maxRetries = 3;
  static const int _syncDelayMs = 1000;

  BackgroundSyncService({
    required SyncQueueRepository repository,
    required this.onItemSynced,
    required this.onItemFailed,
    required this.onQueueUpdated,
  }) : _repository = repository;

  /// Initialize the sync service and start listening to connectivity
  Future<void> initialize() async {
    _connectivity = Connectivity();

    // Get initial connectivity state
    _currentConnectivity = await _connectivity.checkConnectivity();

    // Listen to connectivity changes
    _connectivity.onConnectivityChanged.listen((result) {
      _currentConnectivity = result;
      if (_isOnline()) {
        _processPendingQueue();
      }
    });

    // Process queue on initialization if online
    if (_isOnline()) {
      await Future.delayed(const Duration(seconds: 1));
      _processPendingQueue();
    }
  }

  /// Check if device is online
  bool _isOnline() {
    return _currentConnectivity != ConnectivityResult.none;
  }

  /// Process all pending and failed items in queue
  Future<void> _processPendingQueue() async {
    if (_isSyncing || !_isOnline()) return;

    _isSyncing = true;
    try {
      // Get all pending and failed items
      final pendingItems = await _repository.getPending();
      final failedItems = await _repository.getFailed();
      final itemsToSync = [...pendingItems, ...failedItems];

      if (itemsToSync.isEmpty) {
        _isSyncing = false;
        return;
      }

      // Process each item
      for (final item in itemsToSync) {
        if (!_isOnline()) {
          break; // Stop processing if offline
        }

        await _syncItem(item);
        await Future.delayed(const Duration(milliseconds: _syncDelayMs));
      }

      // Notify about updated queue
      final updatedQueue = await _repository.getAll();
      onQueueUpdated(updatedQueue);
    } finally {
      _isSyncing = false;
    }
  }

  /// Sync a single item with retry logic
  Future<void> _syncItem(SyncQueueItem item) async {
    // Mark as syncing
    var currentItem = item.copyWith(status: SyncItemStatus.syncing);
    await _repository.update(currentItem);

    try {
      // Simulate API call (will be replaced with actual API integration)
      await _performSync(currentItem);

      // Mark as success
      currentItem = currentItem.copyWith(status: SyncItemStatus.success);
      await _repository.update(currentItem);
      onItemSynced(currentItem);
    } catch (e) {
      await _handleSyncError(currentItem, e.toString());
    }
  }

  /// Handle sync errors with retry logic
  Future<void> _handleSyncError(SyncQueueItem item, String errorMessage) async {
    if (item.retryCount < _maxRetries) {
      // Retry
      var retryItem = item.copyWith(
        status: SyncItemStatus.pending,
        retryCount: item.retryCount + 1,
        lastAttemptAt: DateTime.now(),
        errorMessage: null, // Clear error for retry
      );
      await _repository.update(retryItem);
      onItemFailed(
        retryItem,
        'Will retry (${retryItem.retryCount}/$_maxRetries)',
      );

      // Schedule retry with exponential backoff
      final delayMs = (1000 * (item.retryCount + 1)).ceil();
      await Future.delayed(Duration(milliseconds: delayMs));

      // Retry immediately if online
      if (_isOnline()) {
        await _syncItem(retryItem);
      }
    } else {
      // Max retries exceeded, mark as failed
      var failedItem = item.copyWith(
        status: SyncItemStatus.failed,
        lastAttemptAt: DateTime.now(),
        errorMessage: errorMessage,
      );
      await _repository.update(failedItem);
      onItemFailed(failedItem, 'Failed after $_maxRetries attempts');
    }
  }

  /// Perform the actual sync (simulated)
  Future<void> _performSync(SyncQueueItem item) async {
    // Simulate API call with random failure for demo
    await Future.delayed(const Duration(milliseconds: 800));

    // 85% success rate for demo
    final isSuccess = DateTime.now().millisecond % 100 < 85;

    if (!isSuccess) {
      throw Exception('Network error: Unable to reach server');
    }
  }

  /// Manual retry for a specific failed item
  Future<void> retryItem(String itemId) async {
    final allItems = await _repository.getAll();
    final item = allItems.firstWhere(
      (i) => i.id == itemId,
      orElse: () => throw Exception('Item not found'),
    );

    if (item.status == SyncItemStatus.failed) {
      var retryItem = item.copyWith(
        status: SyncItemStatus.pending,
        errorMessage: null,
      );
      await _repository.update(retryItem);

      if (_isOnline()) {
        await _syncItem(retryItem);
        final updatedQueue = await _repository.getAll();
        onQueueUpdated(updatedQueue);
      }
    }
  }

  /// Get current connectivity status
  bool get isOnline => _isOnline();

  /// Get current syncing status
  bool get isSyncing => _isSyncing;
}
