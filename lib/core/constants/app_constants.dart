class AppConstants {
  // Durations
  static const Duration splashScreenDuration = Duration(seconds: 2);
  static const Duration initializationTimeout = Duration(seconds: 10);

  // Database
  static const String hiveAppDirPrefix = 'syncora_app';

  // Error messages
  static const String databaseInitError = 'Failed to initialize local database';
  static const String connectivityCheckError =
      'Failed to check internet connectivity';
  static const String initializationError = 'Initialization failed';

  // Strings
  static const String appTitle = 'Syncora';
}
