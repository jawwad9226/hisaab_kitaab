import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:hisaab_kitaab/models/party.dart';
import 'package:hisaab_kitaab/models/transaction.dart' as models;
import 'package:hisaab_kitaab/models/photo.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'hisaab_kitaab.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE parties (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        business_name TEXT,
        address TEXT,
        category TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        is_deleted INTEGER DEFAULT 0,
        sync_status INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        party_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        date DATE NOT NULL,
        description TEXT,
        payment_method TEXT,
        category TEXT,
        photo_path TEXT,
        photo_cloud_url TEXT,
        balance_after REAL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        is_deleted INTEGER DEFAULT 0,
        sync_status INTEGER DEFAULT 0,
        FOREIGN KEY (party_id) REFERENCES parties(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE photos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaction_id INTEGER NOT NULL,
        local_path TEXT,
        cloud_url TEXT,
        file_size INTEGER,
        uploaded INTEGER DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (transaction_id) REFERENCES transactions(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE sync_log (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sync_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        status TEXT,
        records_synced INTEGER,
        error_message TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  Future<void> initialize() async {
    await database;
  }

  // Party Operations
  Future<int> addParty(Party party) async {
    final db = await database;
    return await db.insert('parties', party.toMap());
  }

  Future<List<Party>> getAllParties() async {
    final db = await database;
    final result = await db.query('parties', where: 'is_deleted = 0');
    return result.map((map) => Party.fromMap(map)).toList();
  }

  Future<Party?> getPartyById(int id) async {
    final db = await database;
    final result = await db.query('parties', where: 'id = ? AND is_deleted = 0', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Party.fromMap(result.first);
  }

  Future<int> updateParty(Party party) async {
    final db = await database;
    return await db.update(
      'parties',
      party.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [party.id],
    );
  }

  Future<int> deleteParty(int id) async {
    final db = await database;
    return await db.update(
      'parties',
      {'is_deleted': 1, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Transaction Operations
  Future<int> addTransaction(models.Transaction transaction) async {
    final db = await database;
    return await db.insert('transactions', transaction.toMap());
  }

  Future<List<models.Transaction>> getTransactionsByParty(int partyId) async {
    final db = await database;
    final result = await db.query(
      'transactions',
      where: 'party_id = ? AND is_deleted = 0',
      whereArgs: [partyId],
      orderBy: 'date DESC',
    );
    return result.map((map) => models.Transaction.fromMap(map)).toList();
  }

  Future<List<models.Transaction>> getAllTransactions() async {
    final db = await database;
    final result = await db.query(
      'transactions',
      where: 'is_deleted = 0',
      orderBy: 'date DESC',
    );
    return result.map((map) => models.Transaction.fromMap(map)).toList();
  }

  Future<int> updateTransaction(models.Transaction transaction) async {
    final db = await database;
    return await db.update(
      'transactions',
      transaction.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.update(
      'transactions',
      {'is_deleted': 1, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Photo Operations
  Future<int> addPhoto(Photo photo) async {
    final db = await database;
    return await db.insert('photos', photo.toMap());
  }

  Future<List<Photo>> getPhotosByTransaction(int transactionId) async {
    final db = await database;
    final result = await db.query(
      'photos',
      where: 'transaction_id = ?',
      whereArgs: [transactionId],
    );
    return result.map((map) => Photo.fromMap(map)).toList();
  }

  Future<Photo?> getPhotoById(int photoId) async {
    final db = await database;
    final result = await db.query(
      'photos',
      where: 'id = ?',
      whereArgs: [photoId],
    );
    if (result.isNotEmpty) {
      return Photo.fromMap(result.first);
    }
    return null;
  }

  Future<int> deletePhoto(int id) async {
    final db = await database;
    return await db.delete('photos', where: 'id = ?', whereArgs: [id]);
  }

  // Settings Operations
  Future<void> saveSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': key, 'value': value, 'updated_at': DateTime.now().toIso8601String()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final result = await db.query('settings', where: 'key = ?', whereArgs: [key]);
    if (result.isEmpty) return null;
    return result.first['value'] as String?;
  }

  // Sync Operations
  Future<void> logSync(String status, int recordsSynced, {String? errorMessage}) async {
    final db = await database;
    await db.insert('sync_log', {
      'sync_time': DateTime.now().toIso8601String(),
      'status': status,
      'records_synced': recordsSynced,
      'error_message': errorMessage,
    });
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
