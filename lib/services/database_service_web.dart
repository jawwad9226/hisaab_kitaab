import 'package:hisaab_kitaab/models/party.dart';
import 'package:hisaab_kitaab/models/transaction.dart' as models;
import 'package:hisaab_kitaab/models/photo.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  
  // Mock data storage
  final List<Party> _parties = [];
  final List<models.Transaction> _transactions = [];
  final List<Photo> _photos = [];

  // ID counters
  int _nextPartyId = 1;
  int _nextTransactionId = 1;
  int _nextPhotoId = 1;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<void> initialize() async {
    print('Database initialized (Web mode - using in-memory storage)');
  }

  // Party Operations
  Future<int> addParty(Party party) async {
    final newParty = Party(
      id: _nextPartyId++,
      name: party.name,
      phone: party.phone,
      businessName: party.businessName,
      address: party.address,
      category: party.category,
      createdAt: party.createdAt,
      updatedAt: party.updatedAt,
      isDeleted: party.isDeleted,
      syncStatus: party.syncStatus,
    );
    _parties.add(newParty);
    return newParty.id!;
  }

  Future<List<Party>> getAllParties() async {
    return _parties.where((p) => p.isDeleted == false).toList();
  }

  Future<Party?> getPartyById(int id) async {
    try {
      return _parties.firstWhere((p) => p.id == id && p.isDeleted == false);
    } catch (e) {
      return null;
    }
  }

  Future<int> updateParty(Party party) async {
    final index = _parties.indexWhere((p) => p.id == party.id);
    if (index != -1) {
      _parties[index] = party;
      return 1;
    }
    return 0;
  }

  Future<int> deleteParty(int partyId) async {
    final index = _parties.indexWhere((p) => p.id == partyId);
    if (index != -1) {
      _parties[index] = _parties[index].copyWith(isDeleted: true);
      return 1;
    }
    return 0;
  }

  // Transaction Operations
  Future<int> addTransaction(models.Transaction transaction) async {
    final newTransaction = models.Transaction(
      id: _nextTransactionId++,
      partyId: transaction.partyId,
      type: transaction.type,
      amount: transaction.amount,
      date: transaction.date,
      description: transaction.description,
      paymentMethod: transaction.paymentMethod,
      category: transaction.category,
      photoPath: transaction.photoPath,
      photoCloudUrl: transaction.photoCloudUrl,
      balanceAfter: transaction.balanceAfter,
      createdAt: transaction.createdAt,
      updatedAt: transaction.updatedAt,
      isDeleted: transaction.isDeleted,
      syncStatus: transaction.syncStatus,
    );
    _transactions.add(newTransaction);
    return newTransaction.id!;
  }

  Future<List<models.Transaction>> getTransactionsByParty(int partyId) async {
    return _transactions
        .where((t) => t.partyId == partyId && t.isDeleted == false)
        .toList()
        .reversed
        .toList();
  }

  Future<List<models.Transaction>> getAllTransactions() async {
    return _transactions
        .where((t) => t.isDeleted == false)
        .toList()
        .reversed
        .toList();
  }

  Future<int> updateTransaction(models.Transaction transaction) async {
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      _transactions[index] = transaction;
      return 1;
    }
    return 0;
  }

  Future<int> deleteTransaction(int transactionId) async {
    final index = _transactions.indexWhere((t) => t.id == transactionId);
    if (index != -1) {
      _transactions[index] = _transactions[index].copyWith(isDeleted: true);
      return 1;
    }
    return 0;
  }

  // Photo Operations
  Future<int> addPhoto(Photo photo) async {
    final newPhoto = Photo(
      id: _nextPhotoId++,
      transactionId: photo.transactionId,
      localPath: photo.localPath,
      cloudUrl: photo.cloudUrl,
      fileSize: photo.fileSize,
      uploaded: photo.uploaded,
      createdAt: photo.createdAt,
    );
    _photos.add(newPhoto);
    return newPhoto.id!;
  }

  Future<List<Photo>> getPhotosByTransaction(int transactionId) async {
    return _photos.where((p) => p.transactionId == transactionId).toList();
  }

  Future<Photo?> getPhotoById(int photoId) async {
    try {
      return _photos.firstWhere((p) => p.id == photoId);
    } catch (e) {
      return null;
    }
  }

  Future<int> deletePhoto(int photoId) async {
    final index = _photos.indexWhere((p) => p.id == photoId);
    if (index != -1) {
      _photos.removeAt(index);
      return 1;
    }
    return 0;
  }

  // Settings Operations
  Future<void> saveSetting(String key, String value) async {
    print('Setting saved: $key = $value');
  }

  Future<String?> getSetting(String key) async {
    return null;
  }

  // Sync Operations
  Future<void> logSync(String status, int recordCount, {String? error}) async {
    print('Sync logged: $status, Records: $recordCount');
  }

  Future<List<Map<String, dynamic>>> getSyncLog() async {
    return [];
  }

  Future<void> close() async {
    print('Database closed');
  }
}
