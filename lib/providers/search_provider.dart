import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/song_model.dart';
import '../services/firestore_service.dart';

class SearchProvider extends ChangeNotifier {
  final FirestoreService _db = FirestoreService();
  static const _histKey = 'search_history';

  List<SongModel> _results  = [];
  List<String>    _history  = [];
  bool            _loading  = false;
  String          _query    = '';

  List<SongModel> get results  => _results;
  List<String>    get history  => _history;
  bool            get isLoading => _loading;
  String          get query    => _query;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _history = prefs.getStringList(_histKey) ?? [];
    notifyListeners();
  }

  Future<void> search(String query) async {
    _query = query;
    if (query.trim().isEmpty) { _results = []; notifyListeners(); return; }
    _loading = true;
    notifyListeners();
    try {
      _results = await _db.searchSongs(query.trim());
    } catch (_) {
      _results = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> addToHistory(String q) async {
    if (q.trim().isEmpty) return;
    _history.remove(q);
    _history.insert(0, q);
    if (_history.length > 10) _history = _history.sublist(0, 10);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_histKey, _history);
  }

  Future<void> removeFromHistory(String q) async {
    _history.remove(q);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_histKey, _history);
  }

  Future<void> clearHistory() async {
    _history = [];
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_histKey);
  }

  void clearResults() { _results = []; _query = ''; notifyListeners(); }
}