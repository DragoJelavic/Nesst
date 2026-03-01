import 'package:supabase_flutter/supabase_flutter.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    this.name,
    this.avatarUrl,
    this.gender,
    this.coupleId,
    this.createdAt,
  });

  final String id;
  final String email;
  final String? name;
  final String? avatarUrl;
  final String? gender;
  final String? coupleId;
  final DateTime? createdAt;

  bool get isMale => gender == 'M';

  factory AppUser.fromProfile(Map<String, dynamic> profile) {
    return AppUser(
      id: profile['id'] as String,
      email: '',
      name: profile['name'] as String?,
      avatarUrl: profile['avatar_url'] as String?,
      gender: profile['gender'] as String?,
      coupleId: profile['couple_id'] as String?,
      createdAt: profile['created_at'] != null
          ? DateTime.parse(profile['created_at'] as String)
          : null,
    );
  }

  factory AppUser.fromSupabase(User user, Map<String, dynamic> profile) {
    return AppUser(
      id: user.id,
      email: user.email ?? '',
      name: (profile['name'] as String?)?.isNotEmpty == true
          ? profile['name'] as String
          : user.userMetadata?['full_name'] as String?,
      avatarUrl: profile['avatar_url'] as String?,
      gender: profile['gender'] as String?,
      coupleId: profile['couple_id'] as String?,
      createdAt: profile['created_at'] != null
          ? DateTime.parse(profile['created_at'] as String)
          : null,
    );
  }

  AppUser copyWith({
    String? id,
    String? email,
    String? name,
    String? avatarUrl,
    String? gender,
    String? coupleId,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      gender: gender ?? this.gender,
      coupleId: coupleId ?? this.coupleId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
