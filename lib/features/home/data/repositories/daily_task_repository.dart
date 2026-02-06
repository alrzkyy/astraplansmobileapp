import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studdyappv2/features/profile/data/models/user_profile.dart';

class DailyTaskRepository {
  final SharedPreferences prefs;

  DailyTaskRepository(this.prefs);

  Future<List<Map<String, dynamic>>> getDailyTasks(UserProfile? user) async {
    final today = DateTime.now().toIso8601String().split('T')[0]; // YYYY-MM-DD
    final key = 'daily_tasks_$today';

    // 1. Check Local Storage
    if (prefs.containsKey(key)) {
      final jsonStr = prefs.getString(key);
      if (jsonStr != null) {
        final List<dynamic> decoded = jsonDecode(jsonStr);
        return decoded.cast<Map<String, dynamic>>();
      }
    }

    // 2. Fallback to default tasks (Manual generation required for AI)
    return [
      {
        "title": "Review Math Basics",
        "xp": 20,
        "icon": "calculate",
        "color": "blue",
      },
      {
        "title": "Read History Chapter 1",
        "xp": 30,
        "icon": "book",
        "color": "brown",
      },
    ];
  }
}
