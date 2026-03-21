import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/sync_log.dart';
import '/core/constants/app_sizes.dart';
import '/core/constants/string_constants.dart';
import '../../core/constants/sync_constants.dart';

class SyncLogsScreen extends ConsumerWidget {
  const SyncLogsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = <SyncLog>[]; // Mock data for now

    return Scaffold(
      appBar: AppBar(
        title: const Text(StringConstants.syncLogs),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Refresh logs
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () {
              _showClearDialog(context);
            },
          ),
        ],
      ),
      body: logs.isEmpty
          ? _buildEmptyState(context)
          : _buildLogsList(context, logs),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: SyncConstants.emptyStateIconSize,
            color: SyncConstants.emptyStateIconColor,
          ),
          const SizedBox(height: AppSizes.spaceLarge),
          Text(
            StringConstants.noSyncLogs,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSizes.spaceSmall),
          Text(
            StringConstants.syncOperationsAppearHere,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildLogsList(BuildContext context, List<SyncLog> logs) {
    return ListView.builder(
      itemCount: logs.length,
      itemBuilder: (context, index) => _buildLogTile(context, logs[index]),
    );
  }

  Widget _buildLogTile(BuildContext context, SyncLog log) {
    final statusColor = _getStatusColor(log.status);
    final statusIcon = _getStatusIcon(log.status);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingMedium,
        vertical: AppSizes.paddingSmall,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: SyncConstants.logTileMinHeight,
          maxHeight: SyncConstants.logTileMaxHeight,
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingMedium,
            vertical: AppSizes.paddingSmall,
          ),
          leading: Icon(statusIcon, color: statusColor),
          title: Text('${log.operation.toUpperCase()} - ${log.taskId}'),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 2),
              Text(
                _formatDateTime(log.timestamp),
                style: Theme.of(context).textTheme.labelSmall,
              ),
              if (log.errorMessage != null) ...[
                const SizedBox(height: 1),
                Text(
                  log.errorMessage!,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: SyncConstants.errorTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${log.duration}ms',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              if (log.retryAttempt > 0) ...[
                const SizedBox(height: 1),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: SyncConstants.retryBadgeBackgroundColor,
                    borderRadius: BorderRadius.circular(
                      SyncConstants.retryBadgeBorderRadius,
                    ),
                  ),
                  child: Text(
                    'R${log.retryAttempt}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: SyncConstants.retryBadgeTextColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
          onTap: () => _showLogDetails(context, log),
        ),
      ),
    );
  }

  void _showLogDetails(BuildContext context, SyncLog log) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(StringConstants.syncLogDetails),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow(
                StringConstants.operation,
                log.operation.toUpperCase(),
              ),
              _buildDetailRow(StringConstants.taskId, log.taskId),
              _buildDetailRow(StringConstants.status, log.status),
              _buildDetailRow(StringConstants.duration, '${log.duration}ms'),
              _buildDetailRow(
                StringConstants.timestamp,
                _formatDateTime(log.timestamp),
              ),
              _buildDetailRow(
                StringConstants.retryAttempt,
                '${log.retryAttempt}/${log.maxRetries}',
              ),
              if (log.statusCode != null)
                _buildDetailRow(
                  StringConstants.statusCode,
                  '${log.statusCode}',
                ),
              if (log.errorMessage != null)
                _buildDetailRow(StringConstants.error, log.errorMessage!),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(StringConstants.close),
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
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    );
  }

  void _showClearDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(StringConstants.clearLogs),
        content: const Text(StringConstants.clearLogsConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(StringConstants.cancel),
          ),
          TextButton(
            onPressed: () {
              // Clear logs
              Navigator.pop(context);
            },
            child: const Text(
              StringConstants.clear,
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    return switch (status) {
      SyncConstants.statusSuccess => SyncConstants.successColor,
      SyncConstants.statusFailed => SyncConstants.failedColor,
      SyncConstants.statusSyncing => SyncConstants.syncingColor,
      SyncConstants.statusPending => SyncConstants.pendingColor,
      _ => Colors.grey,
    };
  }

  IconData _getStatusIcon(String status) {
    return switch (status) {
      SyncConstants.statusSuccess => SyncConstants.successIcon,
      SyncConstants.statusFailed => SyncConstants.failedIcon,
      SyncConstants.statusSyncing => SyncConstants.syncingIcon,
      SyncConstants.statusPending => SyncConstants.pendingIcon,
      _ => Icons.help_outline,
    };
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return StringConstants.justNow;
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}${StringConstants.minutesAgo}';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}${StringConstants.hoursAgo}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}${StringConstants.daysAgo}';
    } else {
      return '${dateTime.year}-${dateTime.month}-${dateTime.day}';
    }
  }
}
