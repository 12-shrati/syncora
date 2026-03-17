import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/splash_state.dart';
import '../providers/splash_providers.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/constants/app_sizes.dart';

class SplashScreen extends ConsumerWidget {
  final VoidCallback onSuccess;
  final VoidCallback? onError;

  const SplashScreen({super.key, required this.onSuccess, this.onError});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Access splash state
    final splashState = ref.watch(splashControllerProvider);

    // Auto-initialize on first build
    ref.listen(splashInitializerProvider, (previous, next) {
      next.when(
        data: (_) {
          // Initialization complete, navigate based on state
          final currentState = ref.read(splashControllerProvider);
          if (currentState is SplashSuccess) {
            onSuccess();
          }
        },
        error: (error, stackTrace) {
          // Handle error
          onError?.call();
        },
        loading: () {
          // Still loading
        },
      );
    });

    return Scaffold(body: _buildContent(context, splashState));
  }

  Widget _buildContent(BuildContext context, SplashState state) {
    if (state is SplashLoading) {
      return _buildLoading();
    } else if (state is SplashSuccess) {
      return _buildSuccess(state);
    } else if (state is SplashError) {
      return _buildError(context, state);
    }
    return _buildLoading();
  }

  /// Loading state UI
  Widget _buildLoading() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade400, Colors.blue.shade800],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo placeholder - replace with your actual logo
            Container(
              width: AppSizes.containerMedium,
              height: AppSizes.containerMedium,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(
                  AppSizes.borderRadiusXLarge,
                ),
              ),
              child: Center(
                child: Text(
                  StringConstants.appLogo,
                  style: TextStyle(
                    fontSize: AppSizes.fontXXLarge,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade800,
                  ),
                ),
              ),
            ),
            SizedBox(height: AppSizes.spaceXXXLarge),
            Text(
              StringConstants.appTitle,
              style: const TextStyle(
                fontSize: AppSizes.fontXLarge,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: AppSizes.spaceHuge),
            // Loading indicator
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: AppSizes.strokeWidthThick,
            ),
            SizedBox(height: AppSizes.spaceXLarge),
            Text(
              StringConstants.initializing,
              style: const TextStyle(
                fontSize: AppSizes.fontMedium,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Success state UI
  Widget _buildSuccess(SplashSuccess state) {
    final message = state.hasInternet
        ? StringConstants.readyToSync
        : StringConstants.offlineMode;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.green.shade400, Colors.green.shade800],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: AppSizes.containerMedium,
              height: AppSizes.containerMedium,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(
                  AppSizes.borderRadiusXLarge,
                ),
              ),
              child: const Icon(
                Icons.check_circle,
                size: AppSizes.iconLarge,
                color: Colors.green,
              ),
            ),
            SizedBox(height: AppSizes.spaceXXXLarge),
            Text(
              StringConstants.appTitle,
              style: const TextStyle(
                fontSize: AppSizes.fontXLarge,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: AppSizes.spaceXLarge),
            Text(
              message,
              style: const TextStyle(
                fontSize: AppSizes.fontMedium,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Error state UI
  Widget _buildError(BuildContext context, SplashError state) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.red.shade400, Colors.red.shade800],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingXLarge),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: AppSizes.containerMedium,
                height: AppSizes.containerMedium,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(
                    AppSizes.borderRadiusXLarge,
                  ),
                ),
                child: const Icon(
                  Icons.error_outline,
                  size: AppSizes.iconLarge,
                  color: Colors.red,
                ),
              ),
              SizedBox(height: AppSizes.spaceXXXLarge),
              Text(
                StringConstants.initializationError,
                style: const TextStyle(
                  fontSize: AppSizes.fontLarge,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: AppSizes.spaceLarge),
              Text(
                state.message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: AppSizes.fontSmall,
                  color: Colors.white70,
                ),
              ),
              if (state.isNetworkError)
                Padding(
                  padding: const EdgeInsets.only(top: AppSizes.spaceLarge),
                  child: Text(
                    StringConstants.checkInternetMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: AppSizes.fontXSmall,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              SizedBox(height: AppSizes.spaceXXXLarge),
              ElevatedButton(
                onPressed: onError,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.red.shade800,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingXXLarge,
                    vertical: AppSizes.paddingMedium,
                  ),
                ),
                child: const Text(
                  StringConstants.retryButton,
                  style: TextStyle(
                    fontSize: AppSizes.fontMedium,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
