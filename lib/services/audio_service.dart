import 'package:just_audio/just_audio.dart';
import '../models/song_model.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _player = AudioPlayer();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
  }

  AudioPlayer get player => _player;

  Future<void> playSong(SongModel song) async {
    await _player.setUrl(song.audioUrl);
    await _player.play();
  }

  Future<void> playPlaylist(
      List<SongModel> songs, {int initialIndex = 0}) async {
    final playlist = ConcatenatingAudioSource(
      children: songs
          .map((s) => AudioSource.uri(Uri.parse(s.audioUrl)))
          .toList(),
    );
    await _player.setAudioSource(playlist, initialIndex: initialIndex);
    await _player.play();
  }

  Future<void> play()                  => _player.play();
  Future<void> pause()                 => _player.pause();
  Future<void> seekTo(Duration pos)    => _player.seek(pos);
  Future<void> next()                  => _player.seekToNext();
  Future<void> previous()              => _player.seekToPrevious();
  Future<void> setShuffleMode(bool on) => _player.setShuffleModeEnabled(on);
  Future<void> setLoopMode(LoopMode m) => _player.setLoopMode(m);

  Stream<PlayerState> get playerStateStream  => _player.playerStateStream;
  Stream<Duration>    get positionStream     => _player.positionStream;
  Stream<Duration?>   get durationStream     => _player.durationStream;
  Stream<int?>        get currentIndexStream => _player.currentIndexStream;
  Stream<bool>        get shuffleStream      => _player.shuffleModeEnabledStream;
  Stream<LoopMode>    get loopStream         => _player.loopModeStream;

  bool      get isPlaying => _player.playing;
  Duration  get position  => _player.position;
  Duration? get duration  => _player.duration;

  Future<void> dispose()  => _player.dispose();
}