import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '/core/constants/app_sizes.dart';
import '../providers/sync_monitoring_providers.dart';
import 'package:syncora/features/sync/data/services/analytics_service.dart';

class AnalyticsDashboardScreen extends ConsumerWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsSummary = ref.watch(analyticsSummaryProvider);
    final allEvents = ref.watch(allAnalyticsEventsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics Dashboard'), elevation: 0),
      body: analyticsSummary.when(
        data: (summary) => _buildContent(context, summary, allEvents),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildErrorView(context, error.toString()),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AnalyticsSummary summary,
    List<AnalyticsEvent> allEvents,
  ) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Summary section
          _buildSummarySection(context, summary),

          const SizedBox(height: AppSizes.spaceLarge),

          // Events breakdown
          _buildEventsBreakdown(context, summary),

          const SizedBox(height: AppSizes.spaceLarge),

          // Recent events
          _buildRecentEvents(context, allEvents),
        ],
      ),
    );
  }

  Widget _buildSummarySection(BuildContext context, AnalyticsSummary summary) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      margin: const EdgeInsets.all(AppSizes.paddingMedium),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Summary', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSizes.spaceLarge),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildSummaryCard(
                context,
                'Total Events',
                '${summary.totalEvents}',
                Colors.blue,
              ),
              _buildSummaryCard(
                context,
                'Avg Duration',
                '${summary.averageDuration}ms',
                Colors.purple,
              ),
            ],
          ),
          if (summary.timeRange != null) ...[
            const SizedBox(height: AppSizes.spaceMedium),
            Text('Time Range', style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 4),
            Text(
              summary.timeRange!,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: Colors.grey),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: AppSizes.spaceSmall),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }

  Widget _buildEventsBreakdown(BuildContext context, AnalyticsSummary summary) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      margin: const EdgeInsets.all(AppSizes.paddingMedium),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Events by Category',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSizes.spaceMedium),
          if (summary.eventsByCategory.isEmpty)
            Center(
              child: Text(
                'No events recorded',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          else
            ...summary.eventsByCategory.entries.map((entry) {
              final percentage = summary.totalEvents > 0
                  ? (entry.value / summary.totalEvents) * 100
                  : 0.0;
              return Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSizes.paddingSmall,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _capitalize(entry.key),
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        Text(
                          '${entry.value} (${percentage.toStringAsFixed(1)}%)',
                          style: Theme.of(
                            context,
                          ).textTheme.labelSmall?.copyWith(color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: percentage / 100,
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildRecentEvents(BuildContext context, List<AnalyticsEvent> events) {
    final recentEvents = events.take(20).toList();

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMedium),
      margin: const EdgeInsets.all(AppSizes.paddingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Events (${events.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSizes.spaceMedium),
          if (recentEvents.isEmpty)
            Center(
              child: Text(
                'No events recorded',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          else
            ...recentEvents.map((event) => _buildEventTile(context, event)),
        ],
      ),
    );
  }

  Widget _buildEventTile(BuildContext context, AnalyticsEvent event) {
    final color = _getCategoryColor(event.eventCategory);

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingSmall),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getCategoryIcon(event.eventCategory),
            color: color,
            size: 20,
          ),
        ),
        title: Text(
          _humanizeEventName(event.eventName),
          style: Theme.of(
            context,
          ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          _formatDateTime(event.timestamp),
          style: Theme.of(context).textTheme.labelSmall,
        ),
        trailing: event.durationMs > 0
            ? Text(
                '${event.durationMs}ms',
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: Colors.grey),
              )
            : null,
        onTap: () => _showEventDetails(context, event),
      ),
    );
  }

  void _showEventDetails(BuildContext context, AnalyticsEvent event) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Event Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Event Name', event.eventName),
              _buildDetailRow('Category', event.eventCategory),
              _buildDetailRow('Timestamp', _formatDateTime(event.timestamp)),
              if (event.durationMs > 0)
                _buildDetailRow('Duration', '${event.durationMs}ms'),
              if (event.properties.isNotEmpty) ...[
                const SizedBox(height: AppSizes.spaceMedium),
                Text(
                  'Properties',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                ...event.properties.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            '${entry.value}',
                            textAlign: TextAlign.end,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingSmall),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildErrorView(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: AppSizes.spaceLarge),
          Text('Error', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSizes.spaceSmall),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingMedium,
            ),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    return switch (category) {
      'sync' => Colors.blue,
      'error' => Colors.red,
      'network' => Colors.orange,
      'ui' => Colors.purple,
      _ => Colors.grey,
    };
  }

  IconData _getCategoryIcon(String category) {
    return switch (category) {
      'sync' => Icons.sync,
      'error' => Icons.error_outline,
      'network' => Icons.cloud,
      'ui' => Icons.touch_app,
      _ => Icons.event,
    };
  }

  String _humanizeEventName(String name) {
    return name.split('_').map((word) => _capitalize(word)).join(' ');
  }

  String _capitalize(String text) {
    return text[0].toUpperCase() + text.substring(1);
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return '${difference.inSeconds}s ago';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
    }
  }
}
