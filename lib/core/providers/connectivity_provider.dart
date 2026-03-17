import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/connectivity_service.dart';

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

final connectivityProviderStream = StreamProvider<bool>((ref) async* {
  final service = ref.watch(connectivityServiceProvider);

  // Initial check
  yield await service.hasInternet();

  // Listen to changes
  await for (final _ in service.getConnectivityStream()) {
    yield await service.hasInternet();
  }
});
