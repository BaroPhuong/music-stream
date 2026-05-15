class PlaylistModel {
  final String id;
  final String name;
  final String? description;
  final String? coverUrl;
  final String userId;
  final List<String> songIds;
  final bool isPublic;
  final DateTime createdAt;

  const PlaylistModel({
    required this.id,
    required this.name,
    this.description,
    this.coverUrl,
    required this.userId,
    this.songIds = const [],
    this.isPublic = false,
    required this.createdAt,
  });

  factory PlaylistModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return PlaylistModel(
      id: id ?? map['id'] ?? '',
      name: map['name'] ?? 'Playlist',
      description: map['description'],
      coverUrl: map['coverUrl'],
      userId: map['userId'] ?? '',
      songIds: List<String>.from(map['songIds'] ?? []),
      isPublic: map['isPublic'] ?? false,
      createdAt: (map['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'coverUrl': coverUrl,
    'userId': userId,
    'songIds': songIds,
    'isPublic': isPublic,
    'createdAt': createdAt,
  };

  PlaylistModel copyWith({
    String? name,
    String? description,
    String? coverUrl,
    List<String>? songIds,
    bool? isPublic,
  }) =>
      PlaylistModel(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
        coverUrl: coverUrl ?? this.coverUrl,
        userId: userId,
        songIds: songIds ?? this.songIds,
        isPublic: isPublic ?? this.isPublic,
        createdAt: createdAt,
      );
}