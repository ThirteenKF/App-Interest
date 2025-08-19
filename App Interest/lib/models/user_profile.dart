/// Immutable user profile model stored in Firestore under `users/{userId}`.
class UserProfile {
  final String id;
  final String name;
  final String? photoUrl;
  final List<String> interests;
  final List<String> skills;
  final String? profession;
  final String? bio;
  final bool isVisible; // Open/Closed profile
  final bool isVerified;
  final double rating; // 0.0 - 5.0, write-only via Cloud Function
  final List<String> blockedUserIds; // local cache for UI; server rules enforce
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.id,
    required this.name,
    required this.photoUrl,
    required this.interests,
    required this.skills,
    required this.profession,
    required this.bio,
    required this.isVisible,
    required this.isVerified,
    required this.rating,
    required this.blockedUserIds,
    required this.createdAt,
    required this.updatedAt,
  });

  UserProfile copyWith({
    String? name,
    String? photoUrl,
    List<String>? interests,
    List<String>? skills,
    String? profession,
    String? bio,
    bool? isVisible,
    bool? isVerified,
    double? rating,
    List<String>? blockedUserIds,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      interests: interests ?? this.interests,
      skills: skills ?? this.skills,
      profession: profession ?? this.profession,
      bio: bio ?? this.bio,
      isVisible: isVisible ?? this.isVisible,
      isVerified: isVerified ?? this.isVerified,
      rating: rating ?? this.rating,
      blockedUserIds: blockedUserIds ?? this.blockedUserIds,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMapForWrite() {
    return {
      'name': name,
      'photoUrl': photoUrl,
      'interests': interests,
      'skills': skills,
      'profession': profession,
      'bio': bio,
      'isVisible': isVisible,
      'isVerified': isVerified,
      // rating is server-authoritative; clients should not set this directly
      'blockedUserIds': blockedUserIds,
      // For portability in tests, write local timestamps; server may overwrite
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  Map<String, dynamic> toMapForUpdate() {
    return {
      'name': name,
      'photoUrl': photoUrl,
      'interests': interests,
      'skills': skills,
      'profession': profession,
      'bio': bio,
      'isVisible': isVisible,
      'blockedUserIds': blockedUserIds,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  static UserProfile fromMap(String id, Map<String, dynamic> data) {
    return UserProfile(
      id: id,
      name: (data['name'] as String?)?.trim() ?? 'User',
      photoUrl: data['photoUrl'] as String?,
      interests: List<String>.from(data['interests'] ?? const <String>[]),
      skills: List<String>.from(data['skills'] ?? const <String>[]),
      profession: data['profession'] as String?,
      bio: data['bio'] as String?,
      isVisible: (data['isVisible'] as bool?) ?? true,
      isVerified: (data['isVerified'] as bool?) ?? false,
      rating: (data['rating'] is num) ? (data['rating'] as num).toDouble() : 0.0,
      blockedUserIds: List<String>.from(data['blockedUserIds'] ?? const <String>[]),
      createdAt: _parseDate(data['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt: _parseDate(data['updatedAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  static DateTime? _parseDate(dynamic v) {
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v);
    if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
    return null;
  }
}

class Collections {
  static const String users = 'users';
  static const String intents = 'intents'; // subcollection users/{id}/intents
  static const String prekeys = 'prekeys'; // subcollection users/{id}/prekeys
  static const String ephemeralIds = 'ephemeralIds';
}


