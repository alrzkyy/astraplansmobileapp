import 'package:supabase_flutter/supabase_flutter.dart';

class QuizRepository {
  final SupabaseClient _supabase;

  QuizRepository(this._supabase);

  Future<List<Map<String, dynamic>>> getQuestions(String subject) async {
    try {
      final response = await _supabase
          .from('studdy_quiz_questions')
          .select()
          .eq('subject', subject);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching questions: $e');
      return [];
    }
  }

  Future<void> saveQuizHistory({
    required String userId,
    required String subject,
    required int score,
    required int totalQuestions,
    required int xpEarned,
  }) async {
    try {
      await _supabase.from('quiz_history').insert({
        'user_id': userId,
        'subject': subject,
        'activity_type': 'Quiz',
        'score': score,
        'total_questions': totalQuestions,
        'xp_earned': xpEarned,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error saving quiz history: $e');
    }
  }
}
