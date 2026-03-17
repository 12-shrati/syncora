import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/splash/presentation/providers/splash_providers.dart';
import '../../features/task/presentation/screens/dashboard_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => SplashScreenWrapper()),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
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
