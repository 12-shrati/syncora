import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../splash/domain/entities/splash_state.dart';
import '../../../../core/services/database_service.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/constants/app_constants.dart';

class SplashController extends StateNotifier<SplashState> {
  final ConnectivityService _connectivityService;

  SplashController({required ConnectivityService connectivityService})
    : _connectivityService = connectivityService,
      super(const SplashLoading());

  /// Initialize app resources
  Future<void> initializeApp() async {
    try {
      state = const SplashLoading();

      // Step 1: Initialize local database
      await _initializeDatabase();

      // Step 2: Check internet connectivity
      final hasInternet = await _checkConnectivity();

      // Step 3: Simulate any additional initialization if needed
      await Future.delayed(const Duration(milliseconds: 500));

      // Success: Update state with internet status
      state = SplashSuccess(hasInternet: hasInternet);
    } on Exception catch (e) {
      _handleError(e);
    }
  }

  /// Initialize local database
  Future<void> _initializeDatabase() async {
    try {
      await DatabaseService.initializeDatabase();
    } catch (e) {
      throw SplashInitializationException(
        AppConstants.databaseInitError,
        isNetworkError: false,
      );
    }
  }

  /// Check internet connectivity
  Future<bool> _checkConnectivity() async {
    try {
      return await _connectivityService.hasInternet();
    } catch (e) {
      throw SplashInitializationException(
        AppConstants.connectivityCheckError,
        isNetworkError: true,
      );
    }
  }

  /// Handle initialization errors
  void _handleError(Exception error) {
    if (error is SplashInitializationException) {
      state = SplashError(
        message: error.message,
        isNetworkError: error.isNetworkError,
      );
    } else {
      state = SplashError(
        message: '${AppConstants.initializationError}: $error',
        isNetworkError: false,
      );
    }
  }

  /// Retry initialization
  Future<void> retryInitialization() async {
    await initializeApp();
  }
}

class SplashInitializationException implements Exception {
  final String message;
  final bool isNetworkError;

  SplashInitializationException(this.message, {this.isNetworkError = false});

  @override
  String toString() => message;
}
