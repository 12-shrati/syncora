import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '/core/constants/app_sizes.dart';
import '../providers/sync_monitoring_providers.dart';
import 'package:syncora/features/sync/data/services/error_tracking_service.dart';
import 'package:syncora/features/sync/domain/entities/sync_error_entity.dart';

class ErrorTrackingScreen extends ConsumerWidget {
  const ErrorTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final errorStats = ref.watch(errorStatsProvider);
    final allErrors = ref.watch(allErrorsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Error Tracking'),
        elevation: 0,
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(child: Text('Resolved Errors')),
              const PopupMenuItem(child: Text('Clear All')),
            ],
          ),
        ],
      ),
      body: errorStats.when(
        data: (stats) => _buildContent(context, ref, stats, allErrors),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildErrorView(context, error.toString()),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    ErrorStatistics stats,
    List<SyncError> allErrors,
  ) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Statistics section
          _buildStatsSection(context, stats),

          const SizedBox(height: AppSizes.spaceLarge),

          // Error list section
          _buildErrorsSection(context, allErrors),
        ],
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context, ErrorStatistics stats) {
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
            'Error Statistics',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSizes.spaceLarge),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatCard(
                context,
                'Total',
                '${stats.totalErrors}',
                Colors.grey,
              ),
              _buildStatCard(
                context,
                'Unresolved',
                '${stats.unresolvedErrors}',
                Colors.red,
              ),
              _buildStatCard(
                context,
                'Resolved',
                '${stats.resolvedCount}',
                Colors.green,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceLarge),
          _buildProgressBar(context, 'Resolution Rate', stats.resolutionRate),
          const SizedBox(height: AppSizes.spaceMedium),
          Text('Error Types', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSizes.spaceSmall),
          ..._buildErrorTypesList(context, stats.errorsByType),
        ],
      ),
    );
  }

  Widget _buildStatCard(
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
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: AppSizes.spaceSmall),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }

  Widget _buildProgressBar(
    BuildContext context,
    String label,
    double percentage,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.spaceSmall),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: percentage / 100, minHeight: 8),
        ),
      ],
    );
  }

  List<Widget> _buildErrorTypesList(
    BuildContext context,
    Map<String, int> errorsByType,
  ) {
    return errorsByType.entries.map((entry) {
      final color = _getErrorTypeColor(entry.key);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingSmall),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: AppSizes.spaceMedium),
            Expanded(
              child: Text(
                _capitalizeErrorType(entry.key),
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingSmall,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '${entry.value}',
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: color),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildErrorsSection(BuildContext context, List<SyncError> errors) {
    if (errors.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingLarge),
          child: Column(
            children: [
              Icon(
                Icons.check_circle_outline,
                size: 64,
                color: Colors.green[300],
              ),
              const SizedBox(height: AppSizes.spaceMedium),
              Text('No errors', style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingMedium,
            vertical: AppSizes.paddingSmall,
          ),
          child: Text(
            'Recent Errors (${errors.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        ...errors.take(10).map((error) => _buildErrorTile(context, error)),
      ],
    );
  }

  Widget _buildErrorTile(BuildContext context, SyncError error) {
    final color = _getErrorTypeColor(error.errorType);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingMedium,
        vertical: AppSizes.paddingSmall,
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(_getErrorTypeIcon(error.errorType), color: color),
        ),
        title: Text(
          _capitalizeErrorType(error.errorType),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              error.errorMessage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 4),
            Text(
              error.taskId,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: Colors.grey),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (error.statusCode != null)
              Chip(
                label: Text('${error.statusCode}'),
                labelStyle: const TextStyle(fontSize: 12),
              ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: error.isResolved
                    ? Colors.green[100]
                    : Colors.orange[100],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                error.isResolved ? 'Resolved' : 'Active',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: error.isResolved
                      ? Colors.green[900]
                      : Colors.orange[900],
                ),
              ),
            ),
          ],
        ),
        onTap: () => _showErrorDetails(context, error),
      ),
    );
  }

  void _showErrorDetails(BuildContext context, SyncError error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Error Type', error.errorType),
              _buildDetailRow('Task ID', error.taskId),
              _buildDetailRow('Message', error.errorMessage),
              if (error.statusCode != null)
                _buildDetailRow('Status Code', '${error.statusCode}'),
              _buildDetailRow('Failures', '${error.failureCount}'),
              _buildDetailRow('Timestamp', _formatDateTime(error.timestamp)),
              if (error.isResolved && error.resolution != null)
                _buildDetailRow('Resolution', error.resolution!),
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
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Color _getErrorTypeColor(String errorType) {
    return switch (errorType) {
      'network' => Colors.orange,
      'timeout' => Colors.amber,
      'validation' => Colors.blue,
      'server' => Colors.red,
      _ => Colors.grey,
    };
  }

  IconData _getErrorTypeIcon(String errorType) {
    return switch (errorType) {
      'network' => Icons.cloud_off,
      'timeout' => Icons.timer_off,
      'validation' => Icons.info,
      'server' => Icons.error,
      _ => Icons.help_outline,
    };
  }

  String _capitalizeErrorType(String type) {
    return type[0].toUpperCase() + type.substring(1);
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else {
      return '${dateTime.year}-${dateTime.month}-${dateTime.day}';
    }
  }
}
