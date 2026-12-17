class UserModel {
  final String id;
  final String name;
  final String email;
  final String bio;
  final String phone;
  final String avatarUrl;
  final DateTime createdAt;
  final String? fcmToken;
  final List<String> blockedUserIds;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.bio = '',
    required this.phone,
    required this.avatarUrl,
    required this.createdAt,
    this.fcmToken,
    this.blockedUserIds = const [],
  });

  factory UserModel.fromApiMap(Map<String, dynamic> map) {
    final createdAt = map['created_at'];
    return UserModel(
      id: _stringValue(map['id']),
      name: _stringValue(map['name']),
      email: _stringValue(map['email']),
      bio: _stringValue(map['bio']),
      phone: '',
      avatarUrl: _stringValue(map['avatar_url']),
      createdAt: createdAt is String
          ? DateTime.tryParse(createdAt) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  UserModel copyWith({
    String? name,
    String? bio,
    String? phone,
    String? avatarUrl,
    String? fcmToken,
    List<String>? blockedUserIds,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      bio: bio ?? this.bio,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt,
      fcmToken: fcmToken ?? this.fcmToken,
      blockedUserIds: blockedUserIds ?? this.blockedUserIds,
    );
  }

  static String _stringValue(Object? value) => value is String ? value : '';
}
