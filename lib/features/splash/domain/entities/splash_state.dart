import 'package:flutter/foundation.dart';

@immutable
abstract class SplashState {
  const SplashState();
}

class SplashLoading extends SplashState {
  const SplashLoading();
}

class SplashSuccess extends SplashState {
  final bool hasInternet;

  const SplashSuccess({required this.hasInternet});
}

class SplashError extends SplashState {
  final String message;
  final bool isNetworkError;

  const SplashError({required this.message, this.isNetworkError = false});
}
