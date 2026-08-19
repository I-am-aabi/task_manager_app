import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  ConnectivityService() {
    _init();
  }

  Stream<bool> get onConnectivityChanged => _controller.stream;

  Future<void> _init() async {
    final results = await _connectivity.checkConnectivity();
    _controller.add(_hasInternet(results));

    _connectivity.onConnectivityChanged.listen((results) {
      _controller.add(_hasInternet(results));
    });
  }

  bool _hasInternet(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }

  Future<bool> checkConnection() async {
    final results = await _connectivity.checkConnectivity();
    return _hasInternet(results);
  }

  void dispose() {
    _controller.close();
  }
}
