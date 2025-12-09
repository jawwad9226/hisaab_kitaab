import 'package:hisaab_kitaab/models/party.dart';
import 'package:hisaab_kitaab/models/transaction.dart' as models;
import 'package:connectivity_plus/connectivity_plus.dart';

class FirebaseSyncService {
  static final FirebaseSyncService _instance = FirebaseSyncService._internal();
  
  final Connectivity _connectivity = Connectivity();
  bool _isOnline = false;
  DateTime? _lastSyncTime;
  int _syncedRecordCount = 0;
  final List<String> _syncErrors = [];

  factory FirebaseSyncService() {
    return _instance;
  }

  FirebaseSyncService._internal() {
    _initializeConnectivityListener();
  }

  // Getters
  bool get isOnline => _isOnline;
  DateTime? get lastSyncTime => _lastSyncTime;
  int get syncedRecordCount => _syncedRecordCount;
  List<String> get syncErrors => _syncErrors;

  void _initializeConnectivityListener() {
    _connectivity.onConnectivityChanged.listen((result) {
      _isOnline = !result.contains(ConnectivityResult.none);
    });
  }

  // Check initial connectivity
  Future<void> initialize() async {
    final result = await _connectivity.checkConnectivity();
    _isOnline = !result.contains(ConnectivityResult.none);
  }

  // Firebase sync logic (Phase 3)
  Future<void> syncToCloud({
    required List<Party> parties,
    required List<models.Transaction> transactions,
  }) async {
    if (!_isOnline) {
      _syncErrors.add('No internet connection');
      return;
    }

    try {
      // TODO: Implement Firebase sync
      // 1. Get last sync timestamp from Firestore
      final lastSync = _lastSyncTime ?? DateTime(2020);
      
      // 2. Push pending local changes (where sync_status = 0)
      final pendingParties = parties
          .where((p) => p.syncStatus == 0)
          .toList();
      
      final pendingTransactions = transactions
          .where((t) => t.syncStatus == 0)
          .toList();

      // 3. Upload to Firestore
      // await _uploadToFirestore(pendingParties, pendingTransactions);

      // 4. Pull changes from Cloud Firestore
      // final cloudChanges = await _pullFromFirestore(lastSync);
      // await _mergeCloudChanges(cloudChanges);

      // 5. Update sync time
      _lastSyncTime = DateTime.now();
      _syncedRecordCount = pendingParties.length + pendingTransactions.length;
      _syncErrors.clear();

    } catch (e) {
      _syncErrors.add('Sync error: ${e.toString()}');
      print('Sync error: $e');
    }
  }

  // Sync conflict resolution
  Future<void> resolveConflicts({
    required models.Transaction localTransaction,
    required models.Transaction cloudTransaction,
  }) async {
    // Last-write-wins strategy (default)
    if (cloudTransaction.updatedAt.isAfter(localTransaction.updatedAt)) {
      // Use cloud version
      // await db.updateTransaction(cloudTransaction);
    } else {
      // Keep local version, push to cloud
      // await firestore.updateTransaction(localTransaction);
    }
  }

  // Get pending sync records
  Future<Map<String, int>> getPendingSyncCount({
    required List<Party> parties,
    required List<models.Transaction> transactions,
  }) async {
    return {
      'parties': parties.where((p) => p.syncStatus == 0).length,
      'transactions': transactions.where((t) => t.syncStatus == 0).length,
    };
  }

  // Mark records as synced
  Future<void> markAsSynced({
    required List<Party> syncedParties,
    required List<models.Transaction> syncedTransactions,
  }) async {
    // Update sync_status to 1 in local database
    // for (var party in syncedParties) {
    //   await db.updateParty(party.copyWith(syncStatus: 1));
    // }
    // for (var txn in syncedTransactions) {
    //   await db.updateTransaction(txn.copyWith(syncStatus: 1));
    // }
  }

  // Get sync history
  Future<List<SyncRecord>> getSyncHistory() async {
    // TODO: Fetch from Firestore sync_log collection
    return [];
  }

  // Clear sync errors
  void clearErrors() {
    _syncErrors.clear();
  }

  // Manual sync trigger
  Future<void> manualSync({
    required List<Party> parties,
    required List<models.Transaction> transactions,
  }) async {
    await syncToCloud(parties: parties, transactions: transactions);
  }
}

class SyncRecord {
  final DateTime syncTime;
  final String status; // 'success', 'partial', 'failed'
  final int recordCount;
  final String? errorMessage;

  SyncRecord({
    required this.syncTime,
    required this.status,
    required this.recordCount,
    this.errorMessage,
  });

  factory SyncRecord.fromMap(Map<String, dynamic> map) {
    return SyncRecord(
      syncTime: DateTime.parse(map['sync_time']),
      status: map['status'],
      recordCount: map['records_synced'],
      errorMessage: map['error_message'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'sync_time': syncTime.toIso8601String(),
      'status': status,
      'records_synced': recordCount,
      'error_message': errorMessage,
    };
  }
}
