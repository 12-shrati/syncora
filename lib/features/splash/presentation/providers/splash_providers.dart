import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/splash_state.dart';
import '../controllers/splash_controller.dart';
import '../../../../core/services/connectivity_service.dart';

/// Connectivity service provider
final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

/// Splash controller provider
final splashControllerProvider =
    StateNotifierProvider<SplashController, SplashState>((ref) {
      final connectivityService = ref.watch(connectivityServiceProvider);
      return SplashController(connectivityService: connectivityService);
    });

/// Auto-initialize splash on first access
final splashInitializerProvider = FutureProvider<void>((ref) async {
  final controller = ref.read(splashControllerProvider.notifier);
  await controller.initializeApp();
});
