import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:hisaab_kitaab/services/database_service.dart';
import 'package:hisaab_kitaab/models/party.dart';
import 'package:hisaab_kitaab/models/transaction.dart';

class SyncService {
  final DatabaseService dbService;
  final Connectivity connectivity = Connectivity();

  SyncService(this.dbService);

  /// Check if device is online
  Future<bool> isOnline() async {
    final result = await connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  /// Get pending records to sync
  Future<Map<String, dynamic>> getPendingRecords() async {
    final db = await dbService.database;

    // Get pending parties
    final partiesResult = await db.query(
      'parties',
      where: 'sync_status = 0 AND is_deleted = 0',
    );
    final pendingParties = partiesResult.map((p) => Party.fromMap(p)).toList();

    // Get pending transactions
    final txnResult = await db.query(
      'transactions',
      where: 'sync_status = 0 AND is_deleted = 0',
    );
    final pendingTransactions = txnResult.map((t) => Transaction.fromMap(t)).toList();

    return {
      'parties': pendingParties,
      'transactions': pendingTransactions,
    };
  }

  /// Mark record as synced
  Future<void> markAsSynced(String table, int id) async {
    final db = await dbService.database;
    await db.update(
      table,
      {'sync_status': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Mark all records as synced
  Future<int> markAllAsSynced() async {
    final db = await dbService.database;
    int count = 0;

    // Update parties
    count += await db.update(
      'parties',
      {'sync_status': 1},
      where: 'sync_status = 0',
    );

    // Update transactions
    count += await db.update(
      'transactions',
      {'sync_status': 1},
      where: 'sync_status = 0',
    );

    return count;
  }

  /// Perform full sync (simulated - implement actual cloud backend integration)
  Future<Map<String, dynamic>> performSync() async {
    try {
      // Check connectivity
      final online = await isOnline();
      if (!online) {
        return {
          'success': false,
          'message': 'No internet connection',
          'recordsSynced': 0,
        };
      }

      // Get pending records
      final pending = await getPendingRecords();
      final pendingParties = pending['parties'] as List<Party>;
      final pendingTransactions = pending['transactions'] as List<Transaction>;

      int totalRecords = pendingParties.length + pendingTransactions.length;

      // TODO: Implement actual cloud sync here
      // For now, just mark everything as synced
      await markAllAsSynced();

      // Log sync
      await dbService.logSync('success', totalRecords);

      return {
        'success': true,
        'message': 'Sync completed successfully',
        'recordsSynced': totalRecords,
      };
    } catch (e) {
      // Log sync error
      await dbService.logSync('failed', 0, errorMessage: e.toString());

      return {
        'success': false,
        'message': 'Sync failed: ${e.toString()}',
        'recordsSynced': 0,
      };
    }
  }

  /// Get last sync time
  Future<DateTime?> getLastSyncTime() async {
    final db = await dbService.database;
    final result = await db.query(
      'sync_log',
      orderBy: 'sync_time DESC',
      limit: 1,
    );

    if (result.isEmpty) return null;

    final syncTime = result.first['sync_time'] as String?;
    if (syncTime == null) return null;

    try {
      return DateTime.parse(syncTime);
    } catch (e) {
      return null;
    }
  }

  /// Get sync history
  Future<List<Map<String, dynamic>>> getSyncHistory({int limit = 10}) async {
    final db = await dbService.database;
    final result = await db.query(
      'sync_log',
      orderBy: 'sync_time DESC',
      limit: limit,
    );

    return result;
  }

  /// Clear old sync logs (older than days)
  Future<void> clearOldSyncLogs({int daysOld = 30}) async {
    final db = await dbService.database;
    final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));

    await db.delete(
      'sync_log',
      where: 'sync_time < ?',
      whereArgs: [cutoffDate.toIso8601String()],
    );
  }

  /// Listen to connectivity changes
  Stream<bool> connectivityStream() {
    return connectivity.onConnectivityChanged.map((result) {
      return !result.contains(ConnectivityResult.none);
    });
  }
}
