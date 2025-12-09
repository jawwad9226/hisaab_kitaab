import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class SyncViewModel extends ChangeNotifier {
  bool _isOnline = true;
  bool _isSyncing = false;
  String? _lastSyncTime;
  int _syncedRecords = 0;

  bool get isOnline => _isOnline;
  bool get isSyncing => _isSyncing;
  String? get lastSyncTime => _lastSyncTime;
  int get syncedRecords => _syncedRecords;

  SyncViewModel() {
    _initConnectivity();
  }

  void _initConnectivity() {
    Connectivity().onConnectivityChanged.listen((result) {
      _isOnline = !result.contains(ConnectivityResult.none);
      notifyListeners();
    });
  }

  Future<void> checkConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    _isOnline = !result.contains(ConnectivityResult.none);
    notifyListeners();
  }

  Future<void> manualSync() async {
    if (_isSyncing) return;
    
    _isSyncing = true;
    notifyListeners();

    try {
      // Simulate sync delay
      await Future.delayed(const Duration(seconds: 2));
      
      _lastSyncTime = DateTime.now().toString();
      _syncedRecords = 0;
      
      // TODO: Implement actual sync logic with cloud backend
    } catch (e) {
      // Handle sync error
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  void setSyncedRecords(int count) {
    _syncedRecords = count;
    notifyListeners();
  }
}
