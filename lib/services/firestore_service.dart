import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/song_model.dart';
import '../models/album_model.dart';
import '../models/playlist_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;


  Future<List<SongModel>> getAllSongs() async {
    final snap = await _db
        .collection('songs')
        .orderBy('playCount', descending: true)
        .get();
    return snap.docs.map((d) => SongModel.fromMap(d.data(), id: d.id)).toList();
  }

  Future<List<SongModel>> getPopularSongs({int limit = 10}) async {
    final snap = await _db
        .collection('songs')
        .where('isPopular', isEqualTo: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => SongModel.fromMap(d.data(), id: d.id)).toList();
  }

  Future<List<SongModel>> searchSongs(String query) async {
    if (query.isEmpty) return [];
    final q = query.toLowerCase();
    final snap = await _db
        .collection('songs')
        .orderBy('title')
        .startAt([q])
        .endAt(['$q\uf8ff'])
        .limit(20)
        .get();
    return snap.docs.map((d) => SongModel.fromMap(d.data(), id: d.id)).toList();
  }

  Future<List<SongModel>> getSongsByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final songs = <SongModel>[];
    for (var i = 0; i < ids.length; i += 10) {
      final chunk = ids.sublist(i, (i + 10).clamp(0, ids.length));
      final snap = await _db
          .collection('songs')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      songs.addAll(snap.docs.map((d) => SongModel.fromMap(d.data(), id: d.id)));
    }
    return songs;
  }


  Future<List<AlbumModel>> getNewAlbums({int limit = 6}) async {
    final snap = await _db
        .collection('albums')
        .where('isNew', isEqualTo: true)
        .limit(limit)
        .get();
    return snap.docs.map((d) => AlbumModel.fromMap(d.data(), id: d.id)).toList();
  }

  Future<List<AlbumModel>> getAllAlbums() async {
    final snap = await _db
        .collection('albums')
        .orderBy('releaseYear', descending: true)
        .get();
    return snap.docs.map((d) => AlbumModel.fromMap(d.data(), id: d.id)).toList();
  }


  Stream<List<PlaylistModel>> getUserPlaylistsStream(String userId) {
    return _db
        .collection('playlists')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
        snap.docs.map((d) => PlaylistModel.fromMap(d.data(), id: d.id)).toList());
  }

  Future<PlaylistModel> createPlaylist({
    required String userId,
    required String name,
    String? description,
  }) async {
    final ref = _db.collection('playlists').doc();
    final playlist = PlaylistModel(
      id: ref.id,
      name: name,
      description: description,
      userId: userId,
      createdAt: DateTime.now(),
    );
    await ref.set(playlist.toMap());
    return playlist;
  }

  Future<void> addSongToPlaylist(String playlistId, String songId) async {
    await _db.collection('playlists').doc(playlistId).update({
      'songIds': FieldValue.arrayUnion([songId]),
    });
  }

  Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    await _db.collection('playlists').doc(playlistId).update({
      'songIds': FieldValue.arrayRemove([songId]),
    });
  }

  Future<void> deletePlaylist(String playlistId) =>
      _db.collection('playlists').doc(playlistId).delete();


  Stream<List<String>> getFavoriteIdsStream(String userId) {
    return _db.collection('users').doc(userId).snapshots().map((doc) {
      if (!doc.exists) return <String>[];
      return List<String>.from(doc.data()?['favoriteIds'] ?? []);
    });
  }

  Future<void> toggleFavorite(String userId, String songId, bool isCurrentlyFav) async {
    await _db.collection('users').doc(userId).update({
      'favoriteIds': isCurrentlyFav
          ? FieldValue.arrayRemove([songId])
          : FieldValue.arrayUnion([songId]),
    });
  }

  Future<void> incrementPlayCount(String songId) async {
    await _db.collection('songs').doc(songId).update({
      'playCount': FieldValue.increment(1),
    });
  }
}