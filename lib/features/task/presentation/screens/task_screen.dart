import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/providers/connectivity_provider.dart';
import '../providers/task_providers.dart';
import '../states/task_state.dart';
import '../widgets/task_card.dart';
import '../../../sync/presentation/providers/sync_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskState = ref.watch(taskControllerProvider);
    final connectivityState = ref.watch(connectivityProviderStream);
    final totalItemsToSync = ref.watch(totalQueueItemsProvider);
    final hasItemsToSync = ref.watch(hasItemsToSyncProvider);

    // Initialize tasks on first build
    ref.listen(taskInitializerProvider, (previous, next) {
      // Auto-initialize
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(StringConstants.tasksTitle),
        elevation: 0,
        centerTitle: true,
        actions: [
          // Sync Queue Button with Badge
          if (hasItemsToSync)
            Padding(
              padding: const EdgeInsets.only(right: AppSizes.paddingMedium),
              child: Center(
                child: GestureDetector(
                  onTap: () => context.push('/sync'),
                  child: Badge(
                    label: Text(totalItemsToSync.toString()),
                    child: const Icon(Icons.cloud_sync),
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: AppSizes.paddingMedium),
              child: Center(
                child: IconButton(
                  onPressed: () => context.push('/sync'),
                  icon: const Icon(Icons.cloud_off),
                ),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          // Task List
          _buildTaskList(context, ref, taskState),

          // Offline Banner
          connectivityState.when(
            data: (isOnline) {
              if (!isOnline) {
                return Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    color: Colors.orange,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSizes.paddingSmall,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.cloud_off,
                          color: Colors.white,
                          size: AppSizes.iconSmall,
                        ),
                        const SizedBox(width: AppSizes.spaceSmall),
                        Text(
                          StringConstants.offline,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: AppSizes.fontSmall,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
            error: (_, _) => const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Clear editing task provider before creating new task
          ref.read(editingTaskProvider.notifier).state = null;
          context.push('/task/create');
        },
        tooltip: StringConstants.createNewTask,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTaskList(
    BuildContext context,
    WidgetRef ref,
    TaskState taskState,
  ) {
    return taskState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      data: (tasks) {
        if (tasks.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.inbox,
                  size: AppSizes.iconXLarge,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: AppSizes.spaceLarge),
                Text(
                  StringConstants.noTasksMessage,
                  style: TextStyle(
                    fontSize: AppSizes.fontMedium,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(
            top: AppSizes.paddingLarge,
            bottom: AppSizes.paddingHuge,
          ),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return TaskCard(
              task: task,
              onEdit: () => context.push('/task/edit', extra: task),
              onDelete: () => _showDeleteConfirmation(context, ref, task.id),
              onStatusChanged: (newStatus) {
                ref
                    .read(taskControllerProvider.notifier)
                    .updateTaskStatus(task.id, newStatus);
              },
            );
          },
        );
      },
      error: (message) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: AppSizes.iconXLarge,
              color: Colors.red,
            ),
            const SizedBox(height: AppSizes.spaceLarge),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: AppSizes.spaceLarge),
            ElevatedButton(
              onPressed: () {
                ref.read(taskControllerProvider.notifier).fetchTasks();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    WidgetRef ref,
    String taskId,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref
                  .read(taskControllerProvider.notifier)
                  .deleteTask(taskId);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(StringConstants.taskDeletedMessage),
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
