import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/usecases/task_usecases.dart';
import '../controllers/task_controller.dart';
import '../controllers/task_form_controller.dart';
import '../states/task_state.dart';
import '../states/task_form_state.dart';
import '../../../sync/presentation/providers/sync_providers.dart';

/// Connectivity service provider
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return LocalTaskDataSource();
});

/// Use case providers
final getTasksUseCaseProvider = Provider<GetTasksUseCase>((ref) {
  return GetTasksUseCase(ref.watch(taskRepositoryProvider));
});

final createTaskUseCaseProvider = Provider<CreateTaskUseCase>((ref) {
  return CreateTaskUseCase(ref.watch(taskRepositoryProvider));
});

final updateTaskUseCaseProvider = Provider<UpdateTaskUseCase>((ref) {
  return UpdateTaskUseCase(ref.watch(taskRepositoryProvider));
});

final deleteTaskUseCaseProvider = Provider<DeleteTaskUseCase>((ref) {
  return DeleteTaskUseCase(ref.watch(taskRepositoryProvider));
});

/// Task controller provider
final taskControllerProvider = StateNotifierProvider<TaskController, TaskState>(
  (ref) {
    final controller = TaskController(
      getTasksUseCase: ref.watch(getTasksUseCaseProvider),
      createTaskUseCase: ref.watch(createTaskUseCaseProvider),
      updateTaskUseCase: ref.watch(updateTaskUseCaseProvider),
      deleteTaskUseCase: ref.watch(deleteTaskUseCaseProvider),
    );

    // Set sync callback to integrate with sync queue
    controller.setSyncCallback((taskId, type) {
      ref
          .read(syncControllerProvider.notifier)
          .addToQueue(taskId: taskId, type: type);
    });

    return controller;
  },
);

/// Auto-fetch tasks provider
final taskInitializerProvider = FutureProvider<void>((ref) async {
  final controller = ref.read(taskControllerProvider.notifier);
  await controller.fetchTasks();
});

/// Editing task parameter (for form to know which task to edit)
final editingTaskProvider = StateProvider<Task?>((ref) => null);

/// Task form controller provider
final taskFormControllerProvider =
    StateNotifierProvider<TaskFormController, TaskFormState>((ref) {
      final editingTask = ref.watch(editingTaskProvider);
      final taskController = ref.watch(taskControllerProvider.notifier);
      return TaskFormController(
        createTaskUseCase: ref.watch(createTaskUseCaseProvider),
        updateTaskUseCase: ref.watch(updateTaskUseCaseProvider),
        taskController: taskController,
        editingTask: editingTask,
      );
    });
