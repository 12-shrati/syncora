import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

/// Analytics event for sync operations
class AnalyticsEvent {
  final String id;
  final String eventName;
  final String eventCategory;
  final Map<String, dynamic> properties;
  final DateTime timestamp;
  final int durationMs;

  const AnalyticsEvent({
    required this.id,
    required this.eventName,
    required this.eventCategory,
    required this.properties,
    required this.timestamp,
    this.durationMs = 0,
  });

  @override
  String toString() {
    return 'AnalyticsEvent(name: $eventName, category: $eventCategory, timestamp: $timestamp)';
  }
}

/// Service for tracking analytics events
class AnalyticsService {
  final List<AnalyticsEvent> _events = [];
  static const int _maxTrackedEvents = 2000;

  /// Track an event
  Future<void> trackEvent({
    required String eventName,
    required String eventCategory,
    Map<String, dynamic>? properties,
    int durationMs = 0,
  }) async {
    const uuid = Uuid();
    final event = AnalyticsEvent(
      id: uuid.v4(),
      eventName: eventName,
      eventCategory: eventCategory,
      properties: properties ?? {},
      timestamp: DateTime.now(),
      durationMs: durationMs,
    );

    _events.add(event);
    _enforceMaxCapacity();

    if (kDebugMode) {
      print('[Analytics] Event: $eventName ($eventCategory)');
    }

    // In production, send to analytics service (Firebase, Mixpanel, etc.)
    await _sendToAnalyticsBackend(event);
  }

  /// Specific sync events
  Future<void> trackSyncStarted({required int queueSize}) async {
    await trackEvent(
      eventName: 'sync_started',
      eventCategory: 'sync',
      properties: {'queue_size': queueSize},
    );
  }

  Future<void> trackSyncCompleted({
    required int successCount,
    required int failureCount,
    required int durationMs,
  }) async {
    await trackEvent(
      eventName: 'sync_completed',
      eventCategory: 'sync',
      properties: {
        'success_count': successCount,
        'failure_count': failureCount,
        'success_rate': successCount / (successCount + failureCount),
      },
      durationMs: durationMs,
    );
  }

  Future<void> trackItemSynced({
    required String operation, // create, update, delete
    required int durationMs,
    required bool success,
  }) async {
    await trackEvent(
      eventName: 'item_synced',
      eventCategory: 'sync',
      properties: {'operation': operation, 'success': success},
      durationMs: durationMs,
    );
  }

  Future<void> trackErrorOccurred({
    required String errorType,
    required int? statusCode,
  }) async {
    await trackEvent(
      eventName: 'error_occurred',
      eventCategory: 'error',
      properties: {'error_type': errorType, 'status_code': statusCode},
    );
  }

  Future<void> trackRetryAttempt({
    required int retryCount,
    required String errorType,
  }) async {
    await trackEvent(
      eventName: 'retry_attempted',
      eventCategory: 'sync',
      properties: {'retry_count': retryCount, 'error_type': errorType},
    );
  }

  Future<void> trackConnectivityChanged({required bool isOnline}) async {
    await trackEvent(
      eventName: 'connectivity_changed',
      eventCategory: 'network',
      properties: {'is_online': isOnline},
    );
  }

  /// Get event analytics
  List<AnalyticsEvent> getAllEvents() => List.from(_events);

  List<AnalyticsEvent> getEventsByName(String eventName) {
    return _events.where((e) => e.eventName == eventName).toList();
  }

  List<AnalyticsEvent> getEventsByCategory(String category) {
    return _events.where((e) => e.eventCategory == category).toList();
  }

  List<AnalyticsEvent> getEventsInTimeRange(Duration duration) {
    final cutoff = DateTime.now().subtract(duration);
    return _events.where((e) => e.timestamp.isAfter(cutoff)).toList();
  }

  /// Get analytics summary
  AnalyticsSummary getSummary() {
    return AnalyticsSummary(
      totalEvents: _events.length,
      eventsByCategory: _aggregateByCategory(),
      eventsByName: _aggregateByName(),
      averageDuration: _calculateAverageDuration(),
      timeRange: _getTimeRange(),
    );
  }

  Map<String, int> _aggregateByCategory() {
    final result = <String, int>{};
    for (final event in _events) {
      result[event.eventCategory] = (result[event.eventCategory] ?? 0) + 1;
    }
    return result;
  }

  Map<String, int> _aggregateByName() {
    final result = <String, int>{};
    for (final event in _events) {
      result[event.eventName] = (result[event.eventName] ?? 0) + 1;
    }
    return result;
  }

  int _calculateAverageDuration() {
    if (_events.isEmpty) return 0;
    final total = _events.fold<int>(0, (sum, e) => sum + e.durationMs);
    return (total / _events.length).toInt();
  }

  String? _getTimeRange() {
    if (_events.isEmpty) return null;
    _events.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return '${_events.first.timestamp} - ${_events.last.timestamp}';
  }

  void _enforceMaxCapacity() {
    if (_events.length > _maxTrackedEvents) {
      _events.removeRange(0, _events.length - _maxTrackedEvents);
    }
  }

  /// Send event to backend (Firebase, Mixpanel, etc.)
  Future<void> _sendToAnalyticsBackend(AnalyticsEvent event) async {
    // In production, implement actual send logic
    // Example: FirebaseAnalytics.instance.logEvent(...)
    if (kDebugMode) {
      print('[Analytics] Event sent to backend: ${event.eventName}');
    }
  }

  /// Clear all events
  Future<void> clearAll() async {
    _events.clear();
  }
}

/// Analytics summary data class
class AnalyticsSummary {
  final int totalEvents;
  final Map<String, int> eventsByCategory;
  final Map<String, int> eventsByName;
  final int averageDuration;
  final String? timeRange;

  AnalyticsSummary({
    required this.totalEvents,
    required this.eventsByCategory,
    required this.eventsByName,
    required this.averageDuration,
    required this.timeRange,
  });

  @override
  String toString() {
    return 'AnalyticsSummary(total: $totalEvents, categories: ${eventsByCategory.length}, names: ${eventsByName.length})';
  }
}
