import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final networkInfoProvider = Provider<NetworkInfo>((ref) {
  return NetworkInfo(Connectivity());
});

class NetworkInfo {
  final Connectivity _connectivity;

  NetworkInfo(this._connectivity);

  Future<bool> get isConnected async {
    try {
      final result = await _connectivity.checkConnectivity();
      return result.any((result) => result != ConnectivityResult.none);
    } catch (_) {}
    return true;
  }

  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map((event) {
      return event.any((result) => result != ConnectivityResult.none);
    });
  }
}
