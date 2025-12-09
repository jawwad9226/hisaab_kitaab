import 'package:flutter/foundation.dart';
import 'package:hisaab_kitaab/models/transaction.dart';
import 'package:hisaab_kitaab/services/database_service.dart';

class TransactionViewModel extends ChangeNotifier {
  final _dbService = DatabaseService();
  
  List<Transaction> _transactions = [];
  List<Transaction> _partyTransactions = [];
  bool _isLoading = false;
  String? _error;

  List<Transaction> get transactions => _transactions;
  List<Transaction> get partyTransactions => _partyTransactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadAllTransactions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _transactions = await _dbService.getAllTransactions();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTransactionsByParty(int partyId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _partyTransactions = await _dbService.getTransactionsByParty(partyId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _dbService.addTransaction(transaction);
      // Reload data immediately after adding
      await loadAllTransactions();
      // Also reload party transactions if they exist for this party
      await loadTransactionsByParty(transaction.partyId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow; // Re-throw so the UI can handle the error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateTransaction(Transaction transaction) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _dbService.updateTransaction(transaction);
      // Reload data immediately after updating
      await loadAllTransactions();
      // Also reload party transactions if they exist for this party
      await loadTransactionsByParty(transaction.partyId);
      _error = null;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow; // Re-throw so the UI can handle the error
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(int id) async {
    try {
      final transaction = _partyTransactions.firstWhere((t) => t.id == id, orElse: () => _transactions.firstWhere((t) => t.id == id));
      await _dbService.deleteTransaction(id);
      await loadAllTransactions();
      // Also reload party transactions if they exist for this party
      if (_partyTransactions.isNotEmpty) {
        await loadTransactionsByParty(transaction.partyId);
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  double getPartyBalance(int partyId) {
    double balance = 0;
    for (var txn in _partyTransactions.where((t) => t.partyId == partyId)) {
      if (txn.type == 'credit') {
        balance += txn.amount;
      } else if (txn.type == 'payment') {
        balance -= txn.amount;
      }
    }
    return balance;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
