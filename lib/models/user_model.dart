
class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final String? bio;
  final List<String> favoriteIds;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.bio,
    this.favoriteIds = const [],
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? 'Người dùng',
      photoUrl: map['photoUrl'],
      bio: map['bio'],
      favoriteIds: List<String>.from(map['favoriteIds'] ?? []),
      createdAt: (map['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
    'bio': bio,
    'favoriteIds': favoriteIds,
    'createdAt': createdAt,
  };

  UserModel copyWith({
    String? displayName,
    String? photoUrl,
    String? bio,
    List<String>? favoriteIds,
  }) =>
      UserModel(
        uid: uid,
        email: email,
        displayName: displayName ?? this.displayName,
        photoUrl: photoUrl ?? this.photoUrl,
        bio: bio ?? this.bio,
        favoriteIds: favoriteIds ?? this.favoriteIds,
        createdAt: createdAt,
      );
}