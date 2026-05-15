import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song_model.dart';
import '../services/audio_service.dart';
import '../services/recently_played_service.dart';

class PlayerProvider extends ChangeNotifier {
  final AudioService _audio = AudioService();

  SongModel? _currentSong;
  List<SongModel> _queue = [];
  bool _isPlaying = false;
  bool _isLoading = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _shuffleOn = false;
  LoopMode _loopMode = LoopMode.off;

  SongModel? get currentSong => _currentSong;
  List<SongModel> get queue => _queue;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  Duration get position => _position;
  Duration get duration => _duration;
  bool get isShuffleOn => _shuffleOn;
  LoopMode get loopMode => _loopMode;
  bool get hasQueue => _queue.isNotEmpty;

  void init() {
    _audio.playerStateStream.listen((state) {
      _isPlaying = state.playing;
      _isLoading =
          state.processingState == ProcessingState.loading ||
              state.processingState == ProcessingState.buffering;
      notifyListeners();
    });

    _audio.positionStream.listen((pos) {
      _position = pos;
      notifyListeners();
    });

    _audio.durationStream.listen((dur) {
      if (dur != null) {
        _duration = dur;
        notifyListeners();
      }
    });

    _audio.currentIndexStream.listen((idx) {
      if (idx != null && idx < _queue.length) {
        _currentSong = _queue[idx];
        RecentlyPlayedService.addSong(_queue[idx]);
        notifyListeners();
      }
    });

    _audio.shuffleStream.listen((on) {
      _shuffleOn = on;
      notifyListeners();
    });

    _audio.loopStream.listen((m) {
      _loopMode = m;
      notifyListeners();
    });
  }

  Future<void> playSong(SongModel song) async {
    _currentSong = song;
    _queue = [song];
    notifyListeners();
    await _audio.playSong(song);
    await RecentlyPlayedService.addSong(song);
  }

  Future<void> playFromPlaylist(
      List<SongModel> songs, {
        int initialIndex = 0,
      }) async {
    _queue = songs;
    _currentSong = songs[initialIndex];
    notifyListeners();
    await _audio.playPlaylist(songs, initialIndex: initialIndex);
    await RecentlyPlayedService.addSong(songs[initialIndex]);
  }

  Future<void> togglePlayPause() async {
    _isPlaying ? await _audio.pause() : await _audio.play();
  }

  Future<void> seekTo(Duration pos) => _audio.seekTo(pos);

  Future<void> nextSong() => _audio.next();

  Future<void> previousSong() async {
    if (_position.inSeconds > 3) {
      await _audio.seekTo(Duration.zero);
    } else {
      await _audio.previous();
    }
  }

  Future<void> toggleShuffle() => _audio.setShuffleMode(!_shuffleOn);

  Future<void> cycleLoopMode() {
    final next = switch (_loopMode) {
      LoopMode.off => LoopMode.all,
      LoopMode.all => LoopMode.one,
      LoopMode.one => LoopMode.off,
    };
    return _audio.setLoopMode(next);
  }

  void addToQueue(SongModel song) {
    _queue.add(song);
    notifyListeners();
  }

  void removeFromQueue(int index) {
    if (index >= 0 && index < _queue.length) {
      _queue.removeAt(index);
      notifyListeners();
    }
  }
}