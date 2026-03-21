import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/sync_queue_item.dart';
import '../states/sync_state.dart';
import '/core/constants/string_constants.dart';
import '/core/constants/app_sizes.dart';
import '../providers/sync_providers.dart';

class SyncStatusScreen extends ConsumerWidget {
  const SyncStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(syncControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(StringConstants.syncQueue),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(syncControllerProvider.notifier).loadQueue();
            },
          ),
        ],
      ),
      body: () {
        if (syncState is SyncLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (syncState is SyncError) {
          return _buildErrorView(context, syncState.message);
        } else if (syncState is SyncSyncing) {
          return _buildSyncingView(
            context,
            syncState.currentIndex,
            syncState.totalItems,
          );
        } else if (syncState is SyncQueueLoaded) {
          return _buildQueueView(
            context,
            ref,
            syncState.queueItems,
            syncState.pendingCount,
            syncState.syncingCount,
            syncState.failedCount,
            syncState.successCount,
          );
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      }(),
    );
  }

  Widget _buildErrorView(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: AppSizes.spaceLarge),
          Text(
            StringConstants.syncFailed,
            style: Theme.of(context).textTheme.titleLarge,
          ),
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

  Widget _buildSyncingView(
    BuildContext context,
    int currentIndex,
    int totalItems,
  ) {
    final progress = totalItems > 0
        ? (currentIndex / totalItems).toDouble()
        : 0.0;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppSizes.spaceLarge),
          Text(
            StringConstants.syncing,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSizes.spaceSmall),
          Text(
            '$currentIndex${StringConstants.of}$totalItems',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSizes.spaceLarge),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingLarge,
            ),
            child: LinearProgressIndicator(value: progress),
          ),
        ],
      ),
    );
  }

  Widget _buildQueueView(
    BuildContext context,
    WidgetRef ref,
    List<SyncQueueItem> items,
    int pending,
    int syncing,
    int failed,
    int success,
  ) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 64,
              color: Colors.green,
            ),
            const SizedBox(height: AppSizes.spaceLarge),
            Text(
              StringConstants.queueEmpty,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Stats Section
        _buildStatsSection(pending, syncing, failed, success),

        // Action Buttons
        Padding(
          padding: const EdgeInsets.all(AppSizes.paddingLarge),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ref.read(syncControllerProvider.notifier).triggerSync();
                  },
                  icon: const Icon(Icons.cloud_sync),
                  label: const Text(StringConstants.manualSync),
                ),
              ),
              const SizedBox(width: AppSizes.spaceSmall),
              if (failed > 0)
                ElevatedButton.icon(
                  onPressed: () {
                    // Retry all failed items
                    final failedItems = items
                        .where((i) => i.status == SyncItemStatus.failed)
                        .toList();
                    for (final item in failedItems) {
                      ref
                          .read(syncControllerProvider.notifier)
                          .retryItem(item.id);
                    }
                  },
                  icon: const Icon(Icons.restart_alt),
                  label: const Text(StringConstants.retryFailed),
                ),
            ],
          ),
        ),

        // Queue Items List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingLarge,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return _buildQueueItemCard(context, ref, item);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatsSection(int pending, int syncing, int failed, int success) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingLarge),
      color: Colors.grey.withValues(alpha: 0.1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem(StringConstants.pendingStatus, pending, Colors.orange),
          _buildStatItem(StringConstants.syncingStatus, syncing, Colors.blue),
          _buildStatItem(StringConstants.failedStatus, failed, Colors.red),
          _buildStatItem(StringConstants.syncedStatus, success, Colors.green),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: AppSizes.fontLarge,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: AppSizes.spaceXSmall),
        Text(
          label,
          style: const TextStyle(
            fontSize: AppSizes.fontSmall,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildQueueItemCard(
    BuildContext context,
    WidgetRef ref,
    SyncQueueItem item,
  ) {
    final typeColor = _getTypeColor(item.type);
    final statusColor = _getStatusColor(item.status);
    final statusIcon = _getStatusIcon(item.status);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: AppSizes.paddingSmall),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Type Badge
                      Chip(
                        label: Text(
                          _getTypeLabel(item.type),
                          style: const TextStyle(
                            fontSize: AppSizes.fontXSmall,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        backgroundColor: typeColor.withValues(alpha: 0.2),
                        side: BorderSide(color: typeColor),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.paddingSmall,
                        ),
                      ),
                      const SizedBox(height: AppSizes.spaceSmall),
                      Text(
                        '${StringConstants.taskIdPrefix}${item.taskId.substring(0, 8)}...',
                        style: const TextStyle(
                          fontSize: AppSizes.fontSmall,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Status Badge with Icon
                    Chip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            statusIcon,
                            size: AppSizes.iconSmall,
                            color: statusColor,
                          ),
                          const SizedBox(width: AppSizes.spaceXSmall),
                          Text(
                            _getStatusLabel(item.status),
                            style: TextStyle(
                              fontSize: AppSizes.fontXSmall,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: statusColor.withValues(alpha: 0.2),
                      side: BorderSide(color: statusColor),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingSmall,
                      ),
                    ),
                    if (item.retryCount > 0)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: AppSizes.spaceXSmall,
                        ),
                        child: Text(
                          '${StringConstants.retriesPrefix}${item.retryCount}',
                          style: const TextStyle(
                            fontSize: AppSizes.fontXSmall,
                            color: Colors.orange,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),

            // Error Message (if any)
            if (item.errorMessage != null && item.errorMessage!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSizes.spaceMedium),
                child: Container(
                  padding: const EdgeInsets.all(AppSizes.paddingSmall),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(
                      AppSizes.borderRadiusSmall,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 16,
                        color: Colors.red,
                      ),
                      const SizedBox(width: AppSizes.spaceSmall),
                      Expanded(
                        child: Text(
                          item.errorMessage!,
                          style: const TextStyle(
                            fontSize: AppSizes.fontXSmall,
                            color: Colors.red,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Metadata
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.spaceMedium),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Created: ${_formatDateTime(item.createdAt)}',
                    style: const TextStyle(
                      fontSize: AppSizes.fontXSmall,
                      color: Colors.grey,
                    ),
                  ),
                  if (item.lastAttemptAt != null)
                    Text(
                      'Attempted: ${_formatDateTime(item.lastAttemptAt!)}',
                      style: const TextStyle(
                        fontSize: AppSizes.fontXSmall,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
            ),

            // Action Buttons
            if (item.status == SyncItemStatus.failed ||
                item.status == SyncItemStatus.pending)
              Padding(
                padding: const EdgeInsets.only(top: AppSizes.spaceMedium),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (item.status == SyncItemStatus.failed)
                      TextButton.icon(
                        onPressed: () {
                          ref
                              .read(syncControllerProvider.notifier)
                              .retryItem(item.id);
                        },
                        icon: const Icon(Icons.restart_alt, size: 16),
                        label: const Text(StringConstants.retryItem),
                      ),
                    const SizedBox(width: AppSizes.spaceSmall),
                    TextButton.icon(
                      onPressed: () {
                        ref
                            .read(syncControllerProvider.notifier)
                            .removeFromQueue(item.id);
                      },
                      icon: const Icon(Icons.delete_outline, size: 16),
                      label: const Text(StringConstants.removeItem),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getTypeLabel(SyncItemType type) {
    return switch (type) {
      SyncItemType.create => StringConstants.syncTypeCreate,
      SyncItemType.update => StringConstants.syncTypeUpdate,
      SyncItemType.delete => StringConstants.syncTypeDelete,
    };
  }

  Color _getTypeColor(SyncItemType type) {
    return switch (type) {
      SyncItemType.create => Colors.green,
      SyncItemType.update => Colors.blue,
      SyncItemType.delete => Colors.red,
    };
  }

  String _getStatusLabel(SyncItemStatus status) {
    return switch (status) {
      SyncItemStatus.pending => 'Pending',
      SyncItemStatus.syncing => 'Syncing',
      SyncItemStatus.failed => 'Failed',
      SyncItemStatus.success => 'Success',
    };
  }

  Color _getStatusColor(SyncItemStatus status) {
    return switch (status) {
      SyncItemStatus.pending => Colors.orange,
      SyncItemStatus.syncing => Colors.blue,
      SyncItemStatus.failed => Colors.red,
      SyncItemStatus.success => Colors.green,
    };
  }

  IconData _getStatusIcon(SyncItemStatus status) {
    return switch (status) {
      SyncItemStatus.pending => Icons.schedule,
      SyncItemStatus.syncing => Icons.cloud_sync,
      SyncItemStatus.failed => Icons.error,
      SyncItemStatus.success => Icons.check_circle,
    };
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return StringConstants.now;
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}${StringConstants.minutesAgo}';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}${StringConstants.hoursAgo}';
    } else {
      return '${dateTime.month}/${dateTime.day}/${dateTime.year}';
    }
  }
}
