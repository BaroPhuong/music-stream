
class SongModel {
  final String id;
  final String title;
  final String artist;
  final String? albumId;
  final String? albumName;
  final String coverUrl;
  final String audioUrl;
  final int duration;
  final String? genre;
  final int playCount;
  final bool isPopular;
  final DateTime? createdAt;

  const SongModel({
    required this.id,
    required this.title,
    required this.artist,
    this.albumId,
    this.albumName,
    required this.coverUrl,
    required this.audioUrl,
    this.duration = 0,
    this.genre,
    this.playCount = 0,
    this.isPopular = false,
    this.createdAt,
  });

  factory SongModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return SongModel(
      id: id ?? map['id'] ?? '',
      title: map['title'] ?? 'Unknown',
      artist: map['artist'] ?? 'Unknown Artist',
      albumId: map['albumId'],
      albumName: map['albumName'],
      coverUrl: map['coverUrl'] ?? '',
      audioUrl: map['audioUrl'] ?? '',
      duration: map['duration'] ?? 0,
      genre: map['genre'],
      playCount: map['playCount'] ?? 0,
      isPopular: map['isPopular'] ?? false,
      createdAt: (map['createdAt'] as dynamic)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'artist': artist,
    'albumId': albumId,
    'albumName': albumName,
    'coverUrl': coverUrl,
    'audioUrl': audioUrl,
    'duration': duration,
    'genre': genre,
    'playCount': playCount,
    'isPopular': isPopular,
    'createdAt': createdAt,
  };

  String get durationFormatted {
    final m = duration ~/ 60;
    final s = duration % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}