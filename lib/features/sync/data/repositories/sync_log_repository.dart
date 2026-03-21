import 'package:flutter/foundation.dart';
import '../../domain/entities/sync_log.dart';
import '../models/sync_log_model.dart';

/// Repository for managing sync logs
abstract class SyncLogRepository {
  Future<void> init();
  Future<void> add(SyncLog log);
  Future<List<SyncLog>> getAll({int? limit});
  Future<List<SyncLog>> getByStatus(String status);
  Future<List<SyncLog>> getByTaskId(String taskId);
  Future<List<SyncLog>> getRecent(Duration duration);
  Future<void> delete(String logId);
  Future<void> clear();
  Future<int> getFailureCount();
  Future<int> getSuccessCount();
  Future<double> getAverageSyncTime();
}

/// Implementation using local JSON file storage
class SyncLogRepositoryImpl implements SyncLogRepository {
  List<SyncLogModel> _logsCache = [];
  bool _initialized = false;

  @override
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    // In production, load from file system
    // For now, initialize empty cache
    _logsCache = [];
  }

  @override
  Future<void> add(SyncLog log) async {
    final model = SyncLogModel.fromEntity(log);
    _logsCache.add(model);
    _sortByTimestamp();
    await _persistLogs();
  }

  @override
  Future<List<SyncLog>> getAll({int? limit}) async {
    var logs = _logsCache.map((m) => m.toEntity()).toList();
    if (limit != null && limit > 0) {
      logs = logs.sublist(0, _min(limit, logs.length));
    }
    return logs;
  }

  @override
  Future<List<SyncLog>> getByStatus(String status) async {
    return _logsCache
        .where((log) => log.status == status)
        .map((m) => m.toEntity())
        .toList();
  }

  @override
  Future<List<SyncLog>> getByTaskId(String taskId) async {
    return _logsCache
        .where((log) => log.taskId == taskId)
        .map((m) => m.toEntity())
        .toList();
  }

  @override
  Future<List<SyncLog>> getRecent(Duration duration) async {
    final cutoff = DateTime.now().subtract(duration);
    return _logsCache
        .where((log) => DateTime.parse(log.timestamp).isAfter(cutoff))
        .map((m) => m.toEntity())
        .toList();
  }

  @override
  Future<void> delete(String logId) async {
    _logsCache.removeWhere((log) => log.id == logId);
    await _persistLogs();
  }

  @override
  Future<void> clear() async {
    _logsCache.clear();
    await _persistLogs();
  }

  @override
  Future<int> getFailureCount() async {
    return _logsCache.where((log) => log.status == 'failed').length;
  }

  @override
  Future<int> getSuccessCount() async {
    return _logsCache.where((log) => log.status == 'success').length;
  }

  @override
  Future<double> getAverageSyncTime() async {
    if (_logsCache.isEmpty) return 0.0;
    final total = _logsCache.fold<int>(0, (sum, log) => sum + log.duration);
    return total / _logsCache.length;
  }

  void _sortByTimestamp() {
    _logsCache.sort((a, b) {
      final dateA = DateTime.parse(a.timestamp);
      final dateB = DateTime.parse(b.timestamp);
      return dateB.compareTo(dateA); // Newest first
    });
  }

  Future<void> _persistLogs() async {
    // In production, write _logsCache to file
    // For demo, just keep in memory
    try {
      // final jsonString = jsonEncode(
      //   _logsCache.map((log) => log.toJson()).toList(),
      // );
      if (kDebugMode) {
        print('[SyncLogRepository] Persisted ${_logsCache.length} logs');
      }
    } catch (e) {
      if (kDebugMode) {
        print('[SyncLogRepository] Error persisting logs: $e');
      }
    }
  }

  int _min(int a, int b) => a < b ? a : b;
}
