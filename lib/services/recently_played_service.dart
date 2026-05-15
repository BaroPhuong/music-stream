import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/song_model.dart';

class RecentlyPlayedService {
  static const _key = 'recently_played';
  static const _maxItems = 10;

  static Future<void> addSong(SongModel song) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getAll();

    list.removeWhere((s) => s.id == song.id);

    list.insert(0, song);

    final trimmed = list.take(_maxItems).toList();

    final jsonList = trimmed
        .map((s) => jsonEncode(s.toMap()))
        .toList();

    await prefs.setStringList(_key, jsonList);
  }

  static Future<List<SongModel>> getAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = prefs.getStringList(_key) ?? [];
      return jsonList
          .map((j) => SongModel.fromMap(
        jsonDecode(j) as Map<String, dynamic>,
      ))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}