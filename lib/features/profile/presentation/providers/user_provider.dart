import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:studdyappv2/features/profile/data/models/user_profile.dart';
import 'package:studdyappv2/features/profile/data/repositories/user_repository.dart';

// Provider for UserRepository
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(Supabase.instance.client);
});

// Provider for current user profile
final userNotifierProvider = StateNotifierProvider<UserNotifier, UserProfile?>((
  ref,
) {
  return UserNotifier(ref);
});

class UserNotifier extends StateNotifier<UserProfile?> {
  final Ref _ref;

  UserNotifier(this._ref) : super(null) {
    _checkCurrentUser();
  }

  UserRepository get _repository => _ref.read(userRepositoryProvider);

  // Check if user is already logged in
  Future<void> _checkCurrentUser() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      await fetchUserProfile(user.id);
    } else {
      // Check for guest session in SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final guestXp = prefs.getInt('guest_xp');
      if (guestXp != null) {
        // Load ALL guest stats
        state = UserProfile(
          id: "guest_id",
          fullName: prefs.getString('guest_username') ?? "Guest Student",
          email: "",
          xp: guestXp,
          studyHours: prefs.getInt('guest_study_hours') ?? 0,
          streak: prefs.getInt('guest_streak') ?? 1,
          roleString: 'guest',
        );
      }
    }
  }

  // Fetch User Profile from Database
  Future<void> fetchUserProfile(String userId) async {
    final user = Supabase.instance.client.auth.currentUser;
    final profile = await _repository.getProfile(userId);

    if (profile != null) {
      state = profile.copyWith(
        email: user?.email,
        avatarUrl: user?.userMetadata?['avatar_url'] as String?,
      );
    } else {
      state = null;
    }
  }

  // Register
  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );

      if (response.user == null) {
        return "Registration failed. Silakan coba lagi.";
      }

      // We wait a brief moment for the DB trigger to create the profile
      await Future.delayed(const Duration(milliseconds: 1000));

      await fetchUserProfile(response.user!.id);

      if (state == null) {
        // Fallback if trigger hasn't finished
        state = UserProfile(
          id: response.user!.id,
          fullName: fullName,
          email: email,
          xp: 0,
          studyHours: 0,
          streak: 1,
          roleString: 'Student',
        );
        await _repository.updateProfile(state!);
      }
      return null;
    } on AuthException catch (e) {
      return _translateAuthError(e.message);
    } catch (e) {
      return "Terjadi kesalahan: $e";
    }
  }

  // Login
  Future<String?> login(String email, String password) async {
    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) return "Login gagal.";

      await fetchUserProfile(response.user!.id);

      if (state == null) {
        // Fallback profile if row missing (should be created by trigger)
        final metaName = response.user!.userMetadata?['full_name'] as String?;
        final newProfile = UserProfile(
          id: response.user!.id,
          fullName: metaName ?? "User",
          email: email,
          xp: 0,
          studyHours: 0,
          streak: 1,
          roleString: 'Student',
        );
        // Only upsert if absolutely necessary as fallback
        await _repository.updateProfile(newProfile);
        state = newProfile;
      }
      return null;
    } on AuthException catch (e) {
      return _translateAuthError(e.message);
    } catch (e) {
      return "Koneksi bermasalah: $e";
    }
  }

  String _translateAuthError(String message) {
    if (message.contains("Invalid login credentials")) {
      return "Email atau password salah.";
    }
    if (message.contains("Email not confirmed")) {
      return "Email belum dikonfirmasi. Silakan cek inbox Anda.";
    }
    if (message.contains("User already registered")) {
      return "Email ini sudah terdaftar.";
    }
    return message;
  }

  // GUEST LOGIN
  Future<void> loginAsGuest() async {
    final prefs = await SharedPreferences.getInstance();
    // Load existing or init defaults
    state = UserProfile(
      id: "guest_id",
      fullName: prefs.getString('guest_username') ?? "Guest Student",
      email: "",
      xp: prefs.getInt('guest_xp') ?? 0,
      studyHours: prefs.getInt('guest_study_hours') ?? 0,
      streak: prefs.getInt('guest_streak') ?? 1,
      roleString: 'guest',
    );
    // Ensure initial save
    _saveGuestData();
  }

  // Logout
  Future<void> logout() async {
    try {
      if (state?.id == "guest_id") {
        state = null;
        return;
      }
      await Supabase.instance.client.auth.signOut();
      state = null;
    } catch (e) {
      print('Logout error: $e');
    }
  }

  // Helpers
  int calculateXp(int difficultyLevel) => difficultyLevel * 10;

  // Sync Data (Save)
  Future<void> _saveGuestData() async {
    if (state == null || state!.id != "guest_id") return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('guest_xp', state!.xp);
    await prefs.setInt('guest_study_hours', state!.studyHours);
    await prefs.setInt('guest_streak', state!.streak);
    await prefs.setString('guest_username', state!.fullName);
  }

  // UPDATE METHODS
  Future<void> addXp(int difficultyLevel) async {
    if (state == null) return;

    final xpGained = calculateXp(difficultyLevel);

    // Also simulate adding study time (e.g. 1 hour per task for demo)
    final newHours = state!.studyHours + 1;

    // Role Calculation
    String newRole = state!.roleString;
    final totalXp = state!.xp + xpGained;

    if (totalXp > 5000) {
      newRole = 'Master';
    } else if (totalXp > 1000) {
      newRole = 'Expert';
    } else {
      newRole = 'Student';
    }

    state = state!.copyWith(
      xp: totalXp,
      studyHours: newHours,
      roleString: newRole,
    );

    if (state!.id == "guest_id") {
      await _saveGuestData();
    } else {
      // Use repository which uses toUpdateJson (no rank, etc.)
      await _repository.updateProfile(state!);
    }
  }

  // Update Profile Data
  Future<String?> updateProfile(String fullName) async {
    if (state == null) return "User not logged in";

    try {
      final updatedProfile = state!.copyWith(fullName: fullName);

      if (state!.id == "guest_id") {
        state = updatedProfile;
        await _saveGuestData();
      } else {
        await _repository.updateProfile(updatedProfile);
        // Also update Supabase metadata if applicable
        await Supabase.instance.client.auth.updateUser(
          UserAttributes(data: {'full_name': fullName}),
        );
        state = updatedProfile;
      }
      return null;
    } catch (e) {
      return "Gagal memperbarui profil: $e";
    }
  }

  // Upload Profile Image
  Future<String?> uploadImage(XFile imageFile) async {
    if (state == null || state!.id == "guest_id") return "Login required";

    try {
      final userId = state!.id;
      final bytes = await imageFile.readAsBytes();
      final path = '$userId.png';

      // Upload with upsert to overwrite existing avatar
      await Supabase.instance.client.storage
          .from('avatars')
          .uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(
              contentType: 'image/png',
              upsert: true,
            ),
          );

      final imageUrl = Supabase.instance.client.storage
          .from('avatars')
          .getPublicUrl(path);

      // Verify URL with timestamp to bust cache if needed
      final timestampedUrl =
          '$imageUrl?t=${DateTime.now().millisecondsSinceEpoch}';

      final updatedProfile = state!.copyWith(avatarUrl: timestampedUrl);
      await _repository.updateProfile(updatedProfile);

      // Update auth metadata
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(data: {'avatar_url': timestampedUrl}),
      );

      state = updatedProfile;
      return null;
    } on StorageException catch (e) {
      print('Storage Error: ${e.message}');
      return "Storage Error: ${e.message}";
    } on PostgrestException catch (e) {
      print('Database Error: ${e.message}');
      return "Database Error: ${e.message}";
    } catch (e) {
      print('General Error: $e');
      return "Gagal mengunggah gambar: $e";
    }
  }

  // Change Password
  Future<String?> changePassword(String newPassword) async {
    if (state == null || state!.id == "guest_id") {
      return "Fitur ini tidak tersedia untuk tamu.";
    }

    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      return null;
    } on AuthException catch (e) {
      return _translateAuthError(e.message);
    } catch (e) {
      return "Terjadi kesalahan: $e";
    }
  }
}
