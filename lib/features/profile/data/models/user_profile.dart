import '../../../../core/enums/user_role.dart';

class UserProfile {
  final String? id; // UUID from Supabase Auth
  final String fullName;
  final String email;
  final int xp;
  final int studyHours;
  final int streak;
  final String roleString;
  final String? avatarUrl;

  UserProfile({
    this.id,
    required this.fullName,
    required this.email,
    required this.xp,
    this.studyHours = 0,
    this.streak = 0,
    required this.roleString,
    this.avatarUrl,
  });

  UserRole get role {
    final norm = roleString.toLowerCase().trim();
    if (norm == 'owner') return UserRole.owner;
    if (norm == 'expert') return UserRole.expert;
    return UserRole.student;
  }

  // Gamification Logic
  int get level => (xp / 100).floor() + 1;
  int get nextLevelXp => level * 100;
  double get levelProgress => (xp % 100) / 100;

  UserProfile copyWith({
    String? id,
    String? fullName,
    String? email,
    int? xp,
    int? studyHours,
    int? streak,
    String? roleString,
    String? avatarUrl,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      xp: xp ?? this.xp,
      studyHours: studyHours ?? this.studyHours,
      streak: streak ?? this.streak,
      roleString: roleString ?? this.roleString,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String?,
      fullName: json['full_name'] as String? ?? 'Guest',
      email:
          json['email'] as String? ??
          'student@studdy.app', // Fallback for existing records
      xp: json['xp'] as int? ?? 0,
      studyHours: json['study_hours'] as int? ?? 0,
      streak: json['streak'] as int? ?? 0,
      roleString: json['role'] as String? ?? 'student',
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'full_name': fullName,
      'email': email,
      'xp': xp,
      'study_hours': studyHours,
      'streak': streak,
      'role': roleString,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
    };
  }

  /// Specialized toJson for profile updates to avoid schema mismatches with computed/missing columns
  Map<String, dynamic> toUpdateJson() {
    return {
      'id': id,
      'full_name': fullName,
      'role': roleString,
      'xp': xp,
      'study_hours': studyHours,
      'streak': streak,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
    };
  }
}
