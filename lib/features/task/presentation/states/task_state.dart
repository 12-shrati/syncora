import 'package:flutter/foundation.dart';
import '../../domain/entities/task.dart';

@immutable
abstract class TaskState {
  const TaskState();

  T when<T>({
    required T Function() loading,
    required T Function(List<Task> tasks) data,
    required T Function(String message) error,
  }) {
    final state = this;
    if (state is TaskLoading) {
      return loading();
    } else if (state is TaskData) {
      return data(state.tasks);
    } else if (state is TaskError) {
      return error(state.message);
    }
    throw UnimplementedError();
  }
}

class TaskLoading extends TaskState {
  const TaskLoading();
}

class TaskData extends TaskState {
  final List<Task> tasks;

  const TaskData(this.tasks);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskData &&
          runtimeType == other.runtimeType &&
          listEquals(tasks, other.tasks);

  @override
  int get hashCode => tasks.hashCode;
}

class TaskError extends TaskState {
  final String message;

  const TaskError(this.message);
}
