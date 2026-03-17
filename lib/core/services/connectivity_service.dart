import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  /// Check if device has internet connection
  Future<bool> hasInternet() async {
    try {
      final result = await _connectivity.checkConnectivity();

      // Check if connection is not none
      return result != ConnectivityResult.none;
    } catch (e) {
      throw ConnectivityException('Failed to check connectivity: $e');
    }
  }

  /// Get current connectivity status stream
  Stream<ConnectivityResult> getConnectivityStream() {
    return _connectivity.onConnectivityChanged;
  }
}

class ConnectivityException implements Exception {
  final String message;

  ConnectivityException(this.message);

  @override
  String toString() => message;
}
