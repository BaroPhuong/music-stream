import 'package:flutter/material.dart';
import '../models/song_model.dart';
import '../models/album_model.dart';
import '../services/firestore_service.dart';

class SongProvider extends ChangeNotifier {
  final FirestoreService _db = FirestoreService();

  List<SongModel>  _allSongs     = [];
  List<SongModel>  _popularSongs = [];
  List<AlbumModel> _newAlbums    = [];
  List<String>     _favoriteIds  = [];

  bool    _isLoading = false;
  String? _error;

  List<SongModel>  get allSongs     => _allSongs;
  List<SongModel>  get popularSongs => _popularSongs;
  List<AlbumModel> get newAlbums    => _newAlbums;
  List<String>     get favoriteIds  => _favoriteIds;
  bool             get isLoading    => _isLoading;
  String?          get error        => _error;

  bool isFavorite(String id) => _favoriteIds.contains(id);

  List<SongModel> getFavoriteSongs() =>
      _allSongs.where((s) => _favoriteIds.contains(s.id)).toList();

  Future<void> loadHomeData() async {
    _isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _db.getPopularSongs(limit: 10),
        _db.getNewAlbums(limit: 6),
        _db.getAllSongs(),
      ]);
      _popularSongs = results[0] as List<SongModel>;
      _newAlbums    = results[1] as List<AlbumModel>;
      _allSongs     = results[2] as List<SongModel>;
      _error = null;
    } catch (_) {
      _error = 'Không thể tải dữ liệu. Kiểm tra kết nối mạng.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void listenToFavorites(String userId) {
    _db.getFavoriteIdsStream(userId).listen((ids) {
      _favoriteIds = ids;
      notifyListeners();
    });
  }

  Future<void> toggleFavorite(String userId, String songId) async {
    final isFav = _favoriteIds.contains(songId);
    if (isFav) {
      _favoriteIds.remove(songId);
    } else {
      _favoriteIds.add(songId);
    }
    notifyListeners();
    await _db.toggleFavorite(userId, songId, isFav);
  }
}