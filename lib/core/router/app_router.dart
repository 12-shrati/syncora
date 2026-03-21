import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/splash/presentation/providers/splash_providers.dart';
import '../../features/task/domain/entities/task.dart';
import '../../features/task/presentation/screens/task_screen.dart';
import '../../features/task/presentation/screens/task_form_screen.dart';
import '../../features/task/presentation/screens/task_detail_screen.dart';
import '../../features/sync/presentation/screens/sync_status_screen.dart';
import '../../features/sync/presentation/screens/sync_logs_screen.dart';
import '../../features/sync/presentation/screens/error_tracking_screen.dart';
import '../../features/sync/presentation/screens/analytics_dashboard_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => SplashScreenWrapper()),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/task/create',
        builder: (context, state) => const TaskFormScreen(),
      ),
      GoRoute(
        path: '/task/edit',
        builder: (context, state) {
          final editingTask = state.extra as Task?;
          return TaskFormScreen(editingTask: editingTask);
        },
      ),
      GoRoute(
        path: '/task/detail',
        builder: (context, state) {
          final task = state.extra as Task;
          return TaskDetailScreen(task: task);
        },
      ),
      GoRoute(
        path: '/sync',
        builder: (context, state) => const SyncStatusScreen(),
      ),
      GoRoute(
        path: '/sync/logs',
        builder: (context, state) => const SyncLogsScreen(),
      ),
      GoRoute(
        path: '/sync/errors',
        builder: (context, state) => const ErrorTrackingScreen(),
      ),
      GoRoute(
        path: '/sync/analytics',
        builder: (context, state) => const AnalyticsDashboardScreen(),
      ),
    ],
  );
});

class SplashScreenWrapper extends ConsumerWidget {
  const SplashScreenWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SplashScreen(
      onSuccess: () {
        context.go('/dashboard');
      },
      onError: () {
        ref.read(splashInitializerProvider);
      },
    );
  }
}
