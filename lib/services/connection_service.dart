import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class ConnectionService extends ChangeNotifier {
  static final ConnectionService _instance = ConnectionService._internal();
  factory ConnectionService() => _instance;
  ConnectionService._internal();

  bool _isConnected = true;
  bool get isConnected => _isConnected;

  void startMonitoring() {
    // Monitor Firebase connection status
    FirebaseDatabase.instance.ref('.info/connected').onValue.listen((event) {
      final newStatus = event.snapshot.value as bool? ?? false;
      if (_isConnected != newStatus) {
        _isConnected = newStatus;
        notifyListeners();
      }
    });
  }

  Future<void> ensureConnection() async {
    if (!_isConnected) {
      debugPrint('Attempting to reconnect to Firebase...');
      // Force a simple read to test connection
      try {
        await FirebaseDatabase.instance.ref('.info/connected').get();
        _isConnected = true;
        notifyListeners();
      } catch (e) {
        debugPrint('Reconnection failed: $e');
        _isConnected = false;
        notifyListeners();
      }
    }
  }
}
