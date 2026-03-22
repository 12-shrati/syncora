import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/task.dart';
import '../providers/task_providers.dart';
import '../providers/selected_task_provider.dart';
import '../states/task_state.dart';
import '/core/constants/string_constants.dart';
import '/core/constants/app_sizes.dart';

class TaskDetailScreen extends ConsumerWidget {
  final Task task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the selected task for updates
    final currentTask = ref.watch(selectedTaskProvider);

    // Also watch the task controller to update selected task when list changes
    final taskState = ref.watch(taskControllerProvider);

    // Set the selected task if not already set or if it's different
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (currentTask == null || currentTask.id != task.id) {
        ref.read(selectedTaskProvider.notifier).state = task;
      } else if (taskState is TaskData) {
        // Update selected task if it exists in the updated task list
        final updatedTask = taskState.tasks.firstWhere(
          (t) => t.id == currentTask.id,
          orElse: () => currentTask,
        );
        if (updatedTask != currentTask) {
          ref.read(selectedTaskProvider.notifier).state = updatedTask;
        }
      }
    });

    // Use the current task from provider, fallback to the passed task
    final displayTask = currentTask ?? task;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/task/edit', extra: displayTask),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              _buildTitleSection(displayTask),
              const SizedBox(height: AppSizes.spaceXXLarge),

              // Status Row
              _buildStatusRow(context, displayTask),
              const SizedBox(height: AppSizes.spaceXXLarge),

              // Priority Section
              _buildPrioritySection(displayTask),
              const SizedBox(height: AppSizes.spaceXXLarge),

              // Due Date Section
              _buildDueDateSection(displayTask),
              const SizedBox(height: AppSizes.spaceXXLarge),

              // Description Section
              if (displayTask.description != null &&
                  displayTask.description!.isNotEmpty) ...[
                _buildDescriptionSection(displayTask),
                const SizedBox(height: AppSizes.spaceXXLarge),
              ],

              // Metadata Section
              _buildMetadataSection(displayTask),
              const SizedBox(height: AppSizes.spaceXXLarge),

              // Action Buttons
              _buildActionButtons(context, ref, displayTask),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleSection(Task displayTask) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          displayTask.title,
          style: const TextStyle(
            fontSize: AppSizes.fontLarge,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusRow(BuildContext context, Task displayTask) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSizes.spaceMedium),
        Row(
          children: [
            _buildStatusChip(displayTask.status),
            const SizedBox(width: AppSizes.spaceMedium),
            _buildSyncStatusChip(displayTask.syncStatus),
          ],
        ),
      ],
    );
  }

  Widget _buildPrioritySection(Task displayTask) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Priority',
          style: const TextStyle(
            fontSize: AppSizes.fontMedium,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSizes.spaceMedium),
        _buildPriorityChip(displayTask.priority),
      ],
    );
  }

  Widget _buildDueDateSection(Task displayTask) {
    if (displayTask.dueDate == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Due Date',
            style: const TextStyle(
              fontSize: AppSizes.fontMedium,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSizes.spaceMedium),
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingMedium),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(AppSizes.borderRadiusSmall),
              color: Colors.grey.shade50,
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, color: Colors.grey.shade400),
                const SizedBox(width: AppSizes.spaceMedium),
                Text(
                  'No due date set',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Due Date',
          style: const TextStyle(
            fontSize: AppSizes.fontMedium,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSizes.spaceMedium),
        Container(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.blue.shade200),
            borderRadius: BorderRadius.circular(AppSizes.borderRadiusSmall),
            color: Colors.blue.shade50,
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_today, color: Colors.blue),
              const SizedBox(width: AppSizes.spaceMedium),
              Text(
                '${displayTask.dueDate!.month}/${displayTask.dueDate!.day}/${displayTask.dueDate!.year}',
                style: const TextStyle(
                  fontSize: AppSizes.fontMedium,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (_isDueSoon(displayTask.dueDate!)) ...[
                const SizedBox(width: AppSizes.spaceMedium),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingSmall,
                    vertical: AppSizes.paddingXSmall,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(
                      AppSizes.borderRadiusSmall,
                    ),
                  ),
                  child: Text(
                    'Due Soon',
                    style: TextStyle(
                      fontSize: AppSizes.fontSmall,
                      color: Colors.orange.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionSection(Task displayTask) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: const TextStyle(
            fontSize: AppSizes.fontMedium,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSizes.spaceMedium),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(AppSizes.borderRadiusSmall),
            color: Colors.grey.shade50,
          ),
          child: Text(
            displayTask.description!,
            style: const TextStyle(fontSize: AppSizes.fontSmall, height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _buildMetadataSection(Task displayTask) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Info',
          style: const TextStyle(
            fontSize: AppSizes.fontMedium,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSizes.spaceMedium),
        _buildMetadataRow('Created', _formatDateTime(displayTask.createdAt)),
        if (displayTask.updatedAt != null) ...[
          const SizedBox(height: AppSizes.spaceMedium),
          _buildMetadataRow('Updated', _formatDateTime(displayTask.updatedAt!)),
        ],
        if (displayTask.completedAt != null) ...[
          const SizedBox(height: AppSizes.spaceMedium),
          _buildMetadataRow(
            'Completed',
            _formatDateTime(displayTask.completedAt!),
          ),
        ],
      ],
    );
  }

  Widget _buildMetadataRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: AppSizes.fontSmall,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: AppSizes.fontSmall,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    WidgetRef ref,
    Task displayTask,
  ) {
    return Column(
      children: [
        // Mark as Completed Button
        if (displayTask.status != TaskStatus.completed)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                final controller = ref.read(taskControllerProvider.notifier);
                controller.updateTaskStatus(
                  displayTask.id,
                  TaskStatus.completed,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Task marked as completed'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              icon: const Icon(Icons.check_circle),
              label: const Text('Mark as Completed'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(
                  vertical: AppSizes.paddingLarge,
                ),
              ),
            ),
          ),
        if (displayTask.status == TaskStatus.completed)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                final controller = ref.read(taskControllerProvider.notifier);
                controller.updateTaskStatus(displayTask.id, TaskStatus.pending);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Task marked as pending'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              icon: const Icon(Icons.restore),
              label: const Text('Mark as Pending'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(
                  vertical: AppSizes.paddingLarge,
                ),
              ),
            ),
          ),
        const SizedBox(height: AppSizes.spaceMedium),
        // Edit Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => context.push('/task/edit', extra: displayTask),
            icon: const Icon(Icons.edit),
            label: const Text('Edit Task'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              padding: const EdgeInsets.symmetric(
                vertical: AppSizes.paddingLarge,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(TaskStatus status) {
    final (label, color) = switch (status) {
      TaskStatus.pending => (StringConstants.pendingStatus, Colors.orange),
      TaskStatus.inProgress => (StringConstants.inProgressStatus, Colors.blue),
      TaskStatus.completed => (StringConstants.completedStatus, Colors.green),
    };

    return Chip(
      label: Text(
        label,
        style: const TextStyle(
          fontSize: AppSizes.fontSmall,
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingMedium,
        vertical: AppSizes.paddingSmall,
      ),
      avatar: Icon(
        status == TaskStatus.completed ? Icons.check_circle : Icons.schedule,
        color: Colors.white,
        size: AppSizes.iconSmall,
      ),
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
              fontSize: AppSizes.fontSmall,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      backgroundColor: color.withValues(alpha: 0.1),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingMedium,
        vertical: AppSizes.paddingSmall,
      ),
      side: BorderSide(color: color.withValues(alpha: 0.3)),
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
              fontSize: AppSizes.fontSmall,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      backgroundColor: color.withValues(alpha: 0.1),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingMedium,
        vertical: AppSizes.paddingSmall,
      ),
      side: BorderSide(color: color.withValues(alpha: 0.3)),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final date = DateTime(dateTime.year, dateTime.month, dateTime.day);

    String dateStr;
    if (date == today) {
      dateStr = 'Today';
    } else if (date == yesterday) {
      dateStr = 'Yesterday';
    } else {
      dateStr = '${date.month}/${date.day}/${date.year}';
    }

    return '$dateStr at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  bool _isDueSoon(DateTime dueDate) {
    final now = DateTime.now();
    final difference = dueDate.difference(now).inDays;
    return difference >= 0 && difference <= 3;
  }
}
