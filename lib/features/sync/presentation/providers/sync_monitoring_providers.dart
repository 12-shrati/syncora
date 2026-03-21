import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncora/features/sync/data/repositories/sync_log_repository.dart';
import 'package:syncora/features/sync/data/services/error_tracking_service.dart';
import 'package:syncora/features/sync/data/services/analytics_service.dart';
import 'package:syncora/features/sync/domain/entities/sync_log.dart';
import 'package:syncora/features/sync/domain/entities/sync_error_entity.dart';

// Sync Log Repository Provider
final syncLogRepositoryProvider = Provider<SyncLogRepository>((ref) {
  return SyncLogRepositoryImpl();
});

// Error Tracking Service Provider
final errorTrackingServiceProvider = Provider<ErrorTrackingService>((ref) {
  return ErrorTrackingService();
});

// Analytics Service Provider
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService();
});

// Sync logs state provider
final syncLogsProvider = FutureProvider<List<SyncLog>>((ref) async {
  final repository = ref.watch(syncLogRepositoryProvider);
  await repository.init();
  return repository.getAll();
});

// Recent sync logs provider (last 24 hours)
final recentSyncLogsProvider = FutureProvider<List<SyncLog>>((ref) async {
  final repository = ref.watch(syncLogRepositoryProvider);
  await repository.init();
  return repository.getRecent(const Duration(hours: 24));
});

// Failed sync logs provider
final failedSyncLogsProvider = FutureProvider<List<SyncLog>>((ref) async {
  final repository = ref.watch(syncLogRepositoryProvider);
  await repository.init();
  return repository.getByStatus('failed');
});

// Sync logs statistics provider
final syncLogsStatsProvider = FutureProvider<SyncLogsStats>((ref) async {
  final repository = ref.watch(syncLogRepositoryProvider);
  await repository.init();

  final all = await repository.getAll();
  final failures = await repository.getFailureCount();
  final successes = await repository.getSuccessCount();
  final avgTime = await repository.getAverageSyncTime();

  return SyncLogsStats(
    totalLogs: all.length,
    successCount: successes,
    failureCount: failures,
    averageSyncTime: avgTime,
    successRate: all.isEmpty ? 0.0 : (successes / (successes + failures)) * 100,
  );
});

// Error tracking statistics provider
final errorStatsProvider = FutureProvider<ErrorStatistics>((ref) async {
  final errorService = ref.watch(errorTrackingServiceProvider);
  return errorService.getStatistics();
});

// Analytics summary provider
final analyticsSummaryProvider = FutureProvider<AnalyticsSummary>((ref) async {
  final analyticsService = ref.watch(analyticsServiceProvider);
  return analyticsService.getSummary();
});

// All errors provider
final allErrorsProvider = Provider<List<SyncError>>((ref) {
  final errorService = ref.watch(errorTrackingServiceProvider);
  return errorService.getAll();
});

// Unresolved errors provider
final unresolvedErrorsProvider = Provider<List<SyncError>>((ref) {
  final errorService = ref.watch(errorTrackingServiceProvider);
  return errorService.getUnresolved();
});

// All analytics events provider
final allAnalyticsEventsProvider = Provider<List<AnalyticsEvent>>((ref) {
  final analyticsService = ref.watch(analyticsServiceProvider);
  return analyticsService.getAllEvents();
});

// Data classes for stats
class SyncLogsStats {
  final int totalLogs;
  final int successCount;
  final int failureCount;
  final double averageSyncTime;
  final double successRate;

  SyncLogsStats({
    required this.totalLogs,
    required this.successCount,
    required this.failureCount,
    required this.averageSyncTime,
    required this.successRate,
  });
}
