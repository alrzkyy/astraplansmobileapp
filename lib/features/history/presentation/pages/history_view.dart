import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:studdyappv2/features/profile/data/models/history_item.dart';

class HistoryView extends ConsumerStatefulWidget {
  const HistoryView({super.key});

  @override
  ConsumerState<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends ConsumerState<HistoryView> {
  final _supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          "Learning History",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _supabase
            .from('quiz_history')
            .stream(primaryKey: ['id'])
            .eq('user_id', _supabase.auth.currentUser?.id ?? '')
            .order('created_at', ascending: false),
        builder: (context, quizSnapshot) {
          return StreamBuilder<List<Map<String, dynamic>>>(
            stream: _supabase
                .from('school_schedule')
                .stream(primaryKey: ['id'])
                .eq('user_id', _supabase.auth.currentUser?.id ?? '')
                .order('created_at', ascending: false),
            builder: (context, taskSnapshot) {
              if (quizSnapshot.connectionState == ConnectionState.waiting &&
                  taskSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final List<HistoryItem> items = [];

              if (quizSnapshot.hasData) {
                for (var q in quizSnapshot.data!) {
                  items.add(
                    HistoryItem(
                      id: q['id'].toString(),
                      title: q['subject'] ?? "Quiz",
                      content:
                          "Scored: ${q['score']} / ${q['total_questions'] ?? 5} (+${q['xp_earned']} XP)",
                      date: DateTime.parse(q['created_at']),
                      type: HistoryType.quiz,
                    ),
                  );
                }
              }

              if (taskSnapshot.hasData) {
                for (var t in taskSnapshot.data!) {
                  items.add(
                    HistoryItem(
                      id: t['id'].toString(),
                      title: t['subject_name'] ?? "Task",
                      content:
                          "${t['task_info'] ?? ''}\nDeadline: ${DateFormat('MMM dd, HH:mm').format(DateTime.parse(t['deadline']))}",
                      date: DateTime.parse(t['created_at'] ?? t['deadline']),
                      type: HistoryType.task,
                    ),
                  );
                }
              }

              // Sort combined list by date descending
              items.sort((a, b) => b.date.compareTo(a.date));

              if (items.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.history_rounded,
                        size: 60,
                        color: Colors.white12,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "No activities recorded yet",
                        style: GoogleFonts.poppins(color: Colors.white24),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isQuiz = item.type == HistoryType.quiz;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isQuiz
                              ? Colors.purple.withValues(alpha: 0.1)
                              : Colors.blue.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isQuiz
                              ? Icons.quiz_rounded
                              : Icons.calendar_today_rounded,
                          color: isQuiz
                              ? Colors.purpleAccent
                              : Colors.blueAccent,
                          size: 22,
                        ),
                      ),
                      title: Text(
                        item.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        item.content,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                      trailing: Text(
                        DateFormat('MMM dd').format(item.date),
                        style: const TextStyle(
                          color: Colors.white24,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
