import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:studdyappv2/features/profile/data/models/user_profile.dart';

class UserRepository {
  final SupabaseClient _supabase;

  UserRepository(this._supabase);

  // Get user profile by ID
  Future<UserProfile?> getProfile(String userId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (response == null) return null;
      return UserProfile.fromJson(response);
    } catch (e) {
      print('Error fetching profile: $e');
      return null;
    }
  }

  // Update or insert user profile
  Future<void> updateProfile(UserProfile user) async {
    try {
      await _supabase.from('profiles').upsert(user.toUpdateJson());
    } catch (e) {
      print('Error updating profile: $e');
      rethrow;
    }
  }

  // Get all profiles for leaderboard
  Future<List<UserProfile>> getLeaderboard() async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .order('xp', ascending: false)
          .limit(100);

      return (response as List)
          .map((json) => UserProfile.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching all profiles: $e');
      return [];
    }
  }
}
