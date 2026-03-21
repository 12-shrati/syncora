import 'package:hive/hive.dart';
import '../../domain/entities/sync_queue_item.dart';

abstract class SyncQueueRepository {
  Future<void> init();
  Future<List<SyncQueueItem>> getAll();
  Future<void> add(SyncQueueItem item);
  Future<void> update(SyncQueueItem item);
  Future<void> remove(String itemId);
  Future<void> clear();
  Future<List<SyncQueueItem>> getPending();
  Future<List<SyncQueueItem>> getFailed();
}

class SyncQueueRepositoryImpl implements SyncQueueRepository {
  static const String _boxName = 'sync_queue';
  late Box<Map<String, dynamic>> _box;

  @override
  Future<void> init() async {
    if (!Hive.isBoxOpen(_boxName)) {
      _box = await Hive.openBox<Map<String, dynamic>>(_boxName);
    } else {
      _box = Hive.box<Map<String, dynamic>>(_boxName);
    }
  }

  @override
  Future<List<SyncQueueItem>> getAll() async {
    return _box.values.map((map) => _toEntity(map)).toList();
  }

  @override
  Future<void> add(SyncQueueItem item) async {
    final hiveMap = _toHiveMap(item);
    await _box.put(item.id, hiveMap);
  }

  @override
  Future<void> update(SyncQueueItem item) async {
    final hiveMap = _toHiveMap(item);
    await _box.put(item.id, hiveMap);
  }

  @override
  Future<void> remove(String itemId) async {
    await _box.delete(itemId);
  }

  @override
  Future<void> clear() async {
    await _box.clear();
  }

  @override
  Future<List<SyncQueueItem>> getPending() async {
    final all = await getAll();
    return all.where((item) => item.status == SyncItemStatus.pending).toList();
  }

  @override
  Future<List<SyncQueueItem>> getFailed() async {
    final all = await getAll();
    return all.where((item) => item.status == SyncItemStatus.failed).toList();
  }

  Map<String, dynamic> _toHiveMap(SyncQueueItem item) {
    return {
      'id': item.id,
      'taskId': item.taskId,
      'type': item.type.toString().split('.').last,
      'status': item.status.toString().split('.').last,
      'errorMessage': item.errorMessage,
      'createdAt': item.createdAt.toIso8601String(),
      'lastAttemptAt': item.lastAttemptAt?.toIso8601String(),
      'retryCount': item.retryCount,
      'taskData': item.taskData,
    };
  }

  SyncQueueItem _toEntity(Map<String, dynamic> hiveMap) {
    return SyncQueueItem(
      id: hiveMap['id'] as String,
      taskId: hiveMap['taskId'] as String,
      type: _parseType(hiveMap['type'] as String),
      status: _parseStatus(hiveMap['status'] as String),
      errorMessage: hiveMap['errorMessage'] as String?,
      createdAt: DateTime.parse(hiveMap['createdAt'] as String),
      lastAttemptAt: hiveMap['lastAttemptAt'] != null
          ? DateTime.parse(hiveMap['lastAttemptAt'] as String)
          : null,
      retryCount: hiveMap['retryCount'] as int? ?? 0,
      taskData: hiveMap['taskData'] as Map<String, dynamic>?,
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
}
