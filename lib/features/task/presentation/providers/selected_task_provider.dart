import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/task.dart';

/// Provider to track the currently selected task for detail view
final selectedTaskProvider = StateProvider<Task?>((ref) => null);
