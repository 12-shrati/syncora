import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../domain/entities/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onDelete;
  final ValueChanged<TaskStatus>? onStatusChanged;
  final VoidCallback? onEdit;

  const TaskCard({
    super.key,
    required this.task,
    this.onDelete,
    this.onStatusChanged,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/task/detail', extra: task),
      child: Card(
        margin: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingLarge,
          vertical: AppSizes.paddingSmall,
        ),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.borderRadiusMedium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title and Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: AppSizes.fontMedium,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: AppSizes.iconSmall,
                        ),
                        color: Colors.blue,
                        onPressed: onEdit,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: AppSizes.iconSmall,
                          minHeight: AppSizes.iconSmall,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          size: AppSizes.iconSmall,
                        ),
                        color: Colors.red,
                        onPressed: onDelete,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: AppSizes.iconSmall,
                          minHeight: AppSizes.iconSmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (task.description != null && task.description!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(
                    top: AppSizes.spaceMedium,
                    bottom: AppSizes.spaceMedium,
                  ),
                  child: Text(
                    task.description!,
                    style: const TextStyle(
                      fontSize: AppSizes.fontSmall,
                      color: Colors.grey,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              const SizedBox(height: AppSizes.spaceMedium),
              // Status, Priority, and Sync Status Chips
              Row(
                children: [
                  // Task Status
                  _buildStatusChip(context, task.status),
                  const SizedBox(width: AppSizes.spaceMedium),
                  // Priority
                  _buildPriorityChip(task.priority),
                  const SizedBox(width: AppSizes.spaceMedium),
                  // Sync Status
                  _buildSyncStatusChip(task.syncStatus),
                ],
              ),
              const SizedBox(height: AppSizes.spaceLarge),
              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (task.status != TaskStatus.completed)
                    TextButton(
                      onPressed: () => onStatusChanged?.call(
                        task.status == TaskStatus.inProgress
                            ? TaskStatus.completed
                            : TaskStatus.inProgress,
                      ),
                      child: Text(
                        task.status == TaskStatus.inProgress
                            ? StringConstants.markComplete
                            : StringConstants.markInProgress,
                        style: const TextStyle(fontSize: AppSizes.fontSmall),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, TaskStatus status) {
    final (label, color) = switch (status) {
      TaskStatus.pending => (StringConstants.pendingStatus, Colors.orange),
      TaskStatus.inProgress => (StringConstants.inProgressStatus, Colors.blue),
      TaskStatus.completed => (StringConstants.completedStatus, Colors.green),
    };

    return Chip(
      label: Text(
        label,
        style: const TextStyle(
          fontSize: AppSizes.fontXSmall,
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingSmall,
        vertical: AppSizes.paddingXSmall,
      ),
    );
  }

  Widget _buildPriorityChip(TaskPriority priority) {
    final (label, color) = switch (priority) {
      TaskPriority.low => (StringConstants.lowPriority, Colors.green),
      TaskPriority.medium => (StringConstants.mediumPriority, Colors.orange),
      TaskPriority.high => (StringConstants.highPriority, Colors.red),
    };

    final icon = switch (priority) {
      TaskPriority.low => Icons.arrow_downward,
      TaskPriority.medium => Icons.horizontal_rule,
      TaskPriority.high => Icons.arrow_upward,
    };

    return Chip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.iconSmall, color: color),
          const SizedBox(width: AppSizes.spaceSmall),
          Text(
            label,
            style: TextStyle(
              fontSize: AppSizes.fontXSmall,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      backgroundColor: color.withValues(alpha: 0.1),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingSmall,
        vertical: AppSizes.paddingXSmall,
      ),
      side: BorderSide(color: color.withValues(alpha: 0.3)),
    );
  }

  Widget _buildSyncStatusChip(SyncStatus syncStatus) {
    final (label, icon, color) = switch (syncStatus) {
      SyncStatus.synced => (
        StringConstants.syncedStatus,
        Icons.check_circle,
        Colors.green,
      ),
      SyncStatus.syncing => (
        StringConstants.syncingStatus,
        Icons.sync,
        Colors.blue,
      ),
      SyncStatus.failed => (
        StringConstants.failedStatus,
        Icons.error,
        Colors.red,
      ),
      SyncStatus.unsynced => (
        StringConstants.unsyncedStatus,
        Icons.cloud_off,
        Colors.grey,
      ),
    };

    return Chip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSizes.iconSmall, color: color),
          const SizedBox(width: AppSizes.spaceSmall),
          Text(
            label,
            style: TextStyle(
              fontSize: AppSizes.fontXSmall,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      backgroundColor: color.withValues(alpha: 0.1),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingSmall,
        vertical: AppSizes.paddingXSmall,
      ),
      side: BorderSide(color: color.withValues(alpha: 0.3)),
    );
  }
}
