import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Broadcasts offline / online transitions for the offline banner.
class NetworkStatusService extends ChangeNotifier {
  bool _offline = false;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool get isOffline => _offline;

  Future<void> start() async {
    await _subscription?.cancel();
    final initial = await Connectivity().checkConnectivity();
    _offline = _isDisconnected(initial);
    notifyListeners();

    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      final next = _isDisconnected(results);
      if (next != _offline) {
        _offline = next;
        notifyListeners();
      }
    });
  }

  bool _isDisconnected(List<ConnectivityResult> results) {
    if (results.isEmpty) return true;
    return results.every((r) => r == ConnectivityResult.none);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
