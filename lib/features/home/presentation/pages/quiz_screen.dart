import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glass_kit/glass_kit.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import 'package:studdyappv2/features/profile/presentation/providers/user_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class QuizScreen extends ConsumerStatefulWidget {
  final String subject;
  const QuizScreen({super.key, required this.subject});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  int _currentIndex = 0;
  int _score = 0;
  bool _answered = false;
  int? _selectedOption;

  // Mock Data (In a real scenario, this should come from AI or DB)
  List<Map<String, dynamic>> get _questions {
    switch (widget.subject) {
      case "Matematika":
        return [
          {
            "q": "Berapakah turunan dari x^2?",
            "options": ["x", "2x", "x^2", "2"],
            "ans": 1,
          },
          {
            "q": "Berapakah 15% dari 200?",
            "options": ["20", "25", "30", "35"],
            "ans": 2,
          },
        ];
      case "Fisika":
        return [
          {
            "q": "Rumus Hukum Newton II adalah...?",
            "options": ["F = mv", "F = ma", "F = m/a", "E = mc^2"],
            "ans": 1,
          },
        ];
      default:
        return [
          {
            "q": "Apa ibu kota Indonesia yang baru?",
            "options": ["Nusantara (IKN)", "Nusantara", "Bandung", "Surabaya"],
            "ans": 1,
          },
        ];
    }
  }

  void _submitAnswer() {
    if (_selectedOption == null) return;

    final correctAns = _questions[_currentIndex]['ans'];
    final isCorrect = _selectedOption == correctAns;

    setState(() {
      _answered = true;
      if (isCorrect) {
        _score++;
      }
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (_currentIndex < _questions.length - 1) {
        setState(() {
          _currentIndex++;
          _answered = false;
          _selectedOption = null;
        });
      } else {
        _finishQuiz();
      }
    });
  }

  void _finishQuiz() async {
    final xpEarned = _score * 20;

    // Update XP in SUPABASE via Provider
    if (xpEarned > 0) {
      await ref.read(userNotifierProvider.notifier).addXp(xpEarned);
    }

    // Save to Quiz History Table
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId != null) {
        await Supabase.instance.client.from('quiz_history').insert({
          'user_id': userId,
          'quiz_title': widget.subject,
          'score': _score,
          'total_questions': _questions.length,
          'xp_earned': xpEarned,
          'created_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      print('Error saving quiz history: $e');
    }

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Kuis Selesai!",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_score == _questions.length)
              FadeInDown(
                child: const Icon(Icons.star, color: Colors.yellow, size: 50),
              )
            else
              const Icon(
                Icons.check_circle_outline,
                color: Colors.blueAccent,
                size: 50,
              ),
            const SizedBox(height: 10),
            Text(
              "Skor Kamu: $_score / ${_questions.length}",
              style: const TextStyle(color: Colors.white70),
            ),
            Text(
              "+$xpEarned XP",
              style: const TextStyle(
                color: Colors.greenAccent,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // Close Dialog
              context.pop(); // Go back to prev screen
            },
            child: const Text(
              "Mantap!",
              style: TextStyle(color: Colors.blueAccent),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final questions = _questions;
    // Safety check just in case index goes out of bounds
    if (_currentIndex >= questions.length) return const SizedBox();

    final currentQ = questions[_currentIndex];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          widget.subject,
          style: const TextStyle(color: Colors.white),
        ),
        leading: IOException(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 80),
              // Progress Bar
              LinearProgressIndicator(
                value: (_currentIndex + 1) / questions.length,
                backgroundColor: Colors.white10,
                color: Colors.purpleAccent,
                borderRadius: BorderRadius.circular(5),
              ),
              const SizedBox(height: 40),

              // Question Card
              FadeInDown(
                key: ValueKey(_currentIndex), // Animate on new question
                child: GlassContainer.clearGlass(
                  height: 200,
                  width: double.infinity,
                  borderRadius: BorderRadius.circular(20),
                  borderColor: Colors.white24,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        currentQ['q'],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Options
              ...List.generate(currentQ['options'].length, (index) {
                final option = currentQ['options'][index];
                Color color = const Color(0xFF2C2C2C);
                Color borderColor = Colors.white10;

                // Logic for coloring
                if (_answered) {
                  if (index == currentQ['ans']) {
                    color = Colors.green.withValues(alpha: 0.2);
                    borderColor = Colors.green;
                  } else if (index == _selectedOption) {
                    color = Colors.red.withValues(alpha: 0.2);
                    borderColor = Colors.red;
                  }
                } else if (_selectedOption == index) {
                  color = Colors.blueAccent.withValues(alpha: 0.2);
                  borderColor = Colors.blueAccent;
                }

                Widget card = Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        option,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      if (_answered && index == currentQ['ans'])
                        const Icon(Icons.check_circle, color: Colors.green)
                      else if (_answered &&
                          index == _selectedOption &&
                          index != currentQ['ans'])
                        const Icon(Icons.cancel, color: Colors.red),
                    ],
                  ),
                );

                // Shake effect if wrong
                if (_answered &&
                    index == _selectedOption &&
                    index != currentQ['ans']) {
                  return ShakeX(child: card);
                }

                // Pulse/Fade effect if correct
                if (_answered && index == currentQ['ans']) {
                  return Pulse(child: card);
                }

                return GestureDetector(
                  onTap: _answered
                      ? null
                      : () {
                          setState(() => _selectedOption = index);
                        },
                  child: card,
                );
              }),

              const Spacer(),

              if (!_answered && _selectedOption != null)
                FadeInUp(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 5,
                      shadowColor: Colors.blueAccent.withValues(alpha: 0.5),
                    ),
                    onPressed: _submitAnswer,
                    child: const Text(
                      "Jawab",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class IOException extends StatelessWidget {
  final VoidCallback onPressed;
  final Icon icon;

  const IOException({super.key, required this.onPressed, required this.icon});

  @override
  Widget build(BuildContext context) {
    return IconButton(onPressed: onPressed, icon: icon);
  }
}
