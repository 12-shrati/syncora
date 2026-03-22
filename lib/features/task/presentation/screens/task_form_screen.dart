import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/task.dart';
import '../controllers/task_form_controller.dart';
import '../providers/task_providers.dart';
import '../states/task_form_state.dart';
import '/core/constants/string_constants.dart';
import '/core/constants/app_sizes.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final Task? editingTask;

  const TaskFormScreen({super.key, this.editingTask});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();

    // Set up for editing if needed
    if (widget.editingTask != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(editingTaskProvider.notifier).state = widget.editingTask;
        _titleController.text = widget.editingTask!.title;
        _descriptionController.text = widget.editingTask!.description ?? '';
      });
    } else {
      // Clear editing task provider for create mode
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(editingTaskProvider.notifier).state = null;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final formState = ref.watch(taskFormControllerProvider);
        final formController = ref.read(taskFormControllerProvider.notifier);

        return formState.when(
          form: (data) => _buildForm(context, ref, data, formController),
          loading: () => _buildLoadingState(context),
          error: (error) =>
              _buildErrorState(context, error, ref, formController),
        );
      },
    );
  }

  Widget _buildForm(
    BuildContext context,
    WidgetRef ref,
    TaskFormData data,
    TaskFormController controller,
  ) {
    final isEditing = data.editingTask != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? StringConstants.editTask : StringConstants.createTaskForm,
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title Field
              _buildTitleField(data, controller),
              const SizedBox(height: AppSizes.spaceLarge),

              // Description Field
              _buildDescriptionField(data, controller),
              const SizedBox(height: AppSizes.spaceLarge),

              // Priority Dropdown
              _buildPriorityDropdown(data, controller),
              const SizedBox(height: AppSizes.spaceLarge),

              // Due Date Picker
              _buildDueDatePicker(context, data, controller),
              const SizedBox(height: AppSizes.spaceXXLarge),

              // Save Button
              _buildSaveButton(data, controller),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleField(TaskFormData data, TaskFormController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          StringConstants.taskTitle,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSizes.spaceMedium),
        TextField(
          controller: _titleController,
          onChanged: controller.updateTitle,
          decoration: InputDecoration(
            hintText: StringConstants.addTaskHint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.borderRadiusMedium),
            ),
            prefixIcon: const Icon(Icons.task_alt),
          ),
          maxLines: 1,
        ),
      ],
    );
  }

  Widget _buildDescriptionField(
    TaskFormData data,
    TaskFormController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          StringConstants.taskDescription,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSizes.spaceMedium),
        TextField(
          controller: _descriptionController,
          onChanged: controller.updateDescription,
          decoration: InputDecoration(
            hintText: StringConstants.taskDescriptionHint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.borderRadiusMedium),
            ),
            prefixIcon: const Icon(Icons.description),
          ),
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildPriorityDropdown(
    TaskFormData data,
    TaskFormController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          StringConstants.taskPriority,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSizes.spaceMedium),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(AppSizes.borderRadiusMedium),
          ),
          child: DropdownButton<TaskPriority>(
            value: data.priority,
            onChanged: (TaskPriority? newValue) {
              if (newValue != null) {
                controller.updatePriority(newValue);
              }
            },
            isExpanded: true,
            underline: SizedBox(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingMedium,
            ),
            items: TaskPriority.values.map((TaskPriority priority) {
              return DropdownMenuItem<TaskPriority>(
                value: priority,
                child: Row(
                  children: [
                    _priorityIcon(priority),
                    const SizedBox(width: AppSizes.spaceMedium),
                    Text(_priorityLabel(priority)),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildDueDatePicker(
    BuildContext context,
    TaskFormData data,
    TaskFormController controller,
  ) {
    final formattedDate = data.dueDate != null
        ? '${data.dueDate!.month}/${data.dueDate!.day}/${data.dueDate!.year}'
        : StringConstants.noDueDateSet;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          StringConstants.taskDueDate,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSizes.spaceMedium),
        GestureDetector(
          onTap: () async {
            final pickedDate = await showDatePicker(
              context: context,
              initialDate: data.dueDate ?? DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime(2100),
            );
            if (pickedDate != null) {
              controller.updateDueDate(pickedDate);
            }
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(AppSizes.borderRadiusMedium),
            ),
            padding: const EdgeInsets.all(AppSizes.paddingMedium),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: Colors.blue),
                const SizedBox(width: AppSizes.spaceMedium),
                Text(formattedDate),
                const Spacer(),
                if (data.dueDate != null)
                  GestureDetector(
                    onTap: () => controller.updateDueDate(null),
                    child: const Icon(Icons.close, color: Colors.red),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(TaskFormData data, TaskFormController controller) {
    final isEnabled =
        !data.isLoading &&
        data.isValid &&
        (data.editingTask == null || data.hasChanges);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: !isEnabled
            ? null
            : () async {
                // Additional validation for edge cases
                if (data.title.isEmpty) {
                  _showValidationDialog('Please enter a task title');
                  return;
                }
                if (data.title.length < 3) {
                  _showValidationDialog('Title must be at least 3 characters');
                  return;
                }

                final success = await controller.saveTask();

                // Navigate back if successful (TaskController handles refresh)
                if (success && mounted) {
                  // Clear editing task provider
                  ref.read(editingTaskProvider.notifier).state = null;
                  Navigator.of(context).pop();
                }
              },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingLarge),
          backgroundColor: isEnabled ? Colors.blue : Colors.grey,
          disabledBackgroundColor: Colors.grey.shade300,
        ),
        child: data.isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                data.editingTask != null
                    ? StringConstants.updateTask
                    : StringConstants.saveTask,
                style: TextStyle(
                  color: isEnabled ? Colors.white : Colors.grey.shade600,
                  fontSize: AppSizes.fontMedium,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(StringConstants.loadingTasks)),
      body: const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    String error,
    WidgetRef ref,
    TaskFormController controller,
  ) {
    return Scaffold(
      appBar: AppBar(title: const Text(StringConstants.initializationError)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: AppSizes.spaceLarge),
            Text(error),
            const SizedBox(height: AppSizes.spaceLarge),
            ElevatedButton(
              onPressed: () => controller.clearForm(),
              child: const Text(StringConstants.tryAgain),
            ),
          ],
        ),
      ),
    );
  }

  String _priorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return StringConstants.lowPriority;
      case TaskPriority.medium:
        return StringConstants.mediumPriority;
      case TaskPriority.high:
        return StringConstants.highPriority;
    }
  }

  Widget _priorityIcon(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return const Icon(Icons.arrow_downward, color: Colors.green);
      case TaskPriority.medium:
        return const Icon(Icons.horizontal_rule, color: Colors.orange);
      case TaskPriority.high:
        return const Icon(Icons.arrow_upward, color: Colors.red);
    }
  }

  void _showValidationDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Validation Error'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
