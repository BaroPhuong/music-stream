import 'package:flutter/material.dart';
import '../models/playlist_model.dart';
import '../services/firestore_service.dart';

class PlaylistProvider extends ChangeNotifier {
  final FirestoreService _db = FirestoreService();
  List<PlaylistModel> _playlists = [];

  List<PlaylistModel> get playlists => _playlists;

  void listenToPlaylists(String userId) {
    _db.getUserPlaylistsStream(userId).listen((list) {
      _playlists = list;
      notifyListeners();
    });
  }

  Future<PlaylistModel?> createPlaylist({
    required String userId,
    required String name,
    String? description,
  }) async {
    try {
      return await _db.createPlaylist(
          userId: userId, name: name, description: description);
    } catch (_) {
      return null;
    }
  }

  Future<void> addSongToPlaylist(String playlistId, String songId) =>
      _db.addSongToPlaylist(playlistId, songId);

  Future<void> removeSongFromPlaylist(String playlistId, String songId) =>
      _db.removeSongFromPlaylist(playlistId, songId);

  Future<void> deletePlaylist(String playlistId) =>
      _db.deletePlaylist(playlistId);
}