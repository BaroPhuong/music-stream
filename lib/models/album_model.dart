class AlbumModel {
  final String id;
  final String title;
  final String artist;
  final String coverUrl;
  final int releaseYear;
  final List<String> songIds;
  final String? genre;
  final bool isNew;

  const AlbumModel({
    required this.id,
    required this.title,
    required this.artist,
    required this.coverUrl,
    required this.releaseYear,
    this.songIds = const [],
    this.genre,
    this.isNew = false,
  });

  factory AlbumModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return AlbumModel(
      id: id ?? map['id'] ?? '',
      title: map['title'] ?? '',
      artist: map['artist'] ?? '',
      coverUrl: map['coverUrl'] ?? '',
      releaseYear: map['releaseYear'] ?? DateTime.now().year,
      songIds: List<String>.from(map['songIds'] ?? []),
      genre: map['genre'],
      isNew: map['isNew'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'artist': artist,
    'coverUrl': coverUrl,
    'releaseYear': releaseYear,
    'songIds': songIds,
    'genre': genre,
    'isNew': isNew,
  };
}