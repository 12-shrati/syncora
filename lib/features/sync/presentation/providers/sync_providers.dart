import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/sync_controller.dart';
import '../states/sync_state.dart';
import '../../data/repositories/sync_queue_repository.dart';

// Sync queue repository provider
final syncQueueRepositoryProvider = Provider<SyncQueueRepository>((ref) {
  return SyncQueueRepositoryImpl();
});

// Sync controller provider
final syncControllerProvider = StateNotifierProvider<SyncController, SyncState>(
  (ref) {
    return SyncController(repository: ref.watch(syncQueueRepositoryProvider));
  },
);

// Sync initializer - initialize the background sync service
final syncInitializerProvider = FutureProvider<void>((ref) async {
  await ref.read(syncControllerProvider.notifier).initialize();
});

// Pending items count provider
final pendingItemsCountProvider = Provider<int>((ref) {
  final state = ref.watch(syncControllerProvider);
  if (state is SyncQueueLoaded) {
    return state.pendingCount;
  }
  return 0;
});

// Failed items count provider
final failedItemsCountProvider = Provider<int>((ref) {
  final state = ref.watch(syncControllerProvider);
  if (state is SyncQueueLoaded) {
    return state.failedCount;
  }
  return 0;
});

// Total queue items provider
final totalQueueItemsProvider = Provider<int>((ref) {
  final state = ref.watch(syncControllerProvider);
  if (state is SyncQueueLoaded) {
    return state.totalCount;
  }
  return 0;
});

// Has items to sync provider (pending or failed)
final hasItemsToSyncProvider = Provider<bool>((ref) {
  final state = ref.watch(syncControllerProvider);
  if (state is SyncQueueLoaded) {
    return state.pendingCount > 0 || state.failedCount > 0;
  }
  return false;
});

// Connectivity status provider (from sync controller)
final syncConnectivityProvider = Provider<bool>((ref) {
  return ref.watch(syncControllerProvider.notifier).isOnline;
});
