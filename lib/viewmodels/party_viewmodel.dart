import 'package:flutter/foundation.dart';
import 'package:hisaab_kitaab/models/party.dart';
import 'package:hisaab_kitaab/services/database_service.dart';

class PartyViewModel extends ChangeNotifier {
  final _dbService = DatabaseService();
  
  List<Party> _parties = [];
  Party? _selectedParty;
  bool _isLoading = false;
  String? _error;

  List<Party> get parties => _parties;
  Party? get selectedParty => _selectedParty;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadParties() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _parties = await _dbService.getAllParties();
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addParty(Party party) async {
    try {
      await _dbService.addParty(party);
      await loadParties();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateParty(Party party) async {
    try {
      await _dbService.updateParty(party);
      await loadParties();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> deleteParty(int id) async {
    try {
      await _dbService.deleteParty(id);
      await loadParties();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> selectParty(int id) async {
    try {
      _selectedParty = await _dbService.getPartyById(id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
