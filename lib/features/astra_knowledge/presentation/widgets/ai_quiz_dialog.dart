import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studdyappv2/features/astra_knowledge/data/services/quiz_generator_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AiQuizDialog extends StatefulWidget {
  final String title;
  final String description;
  final String category;

  const AiQuizDialog({
    super.key,
    required this.title,
    required this.description,
    required this.category,
  });

  @override
  State<AiQuizDialog> createState() => _AiQuizDialogState();
}

class _AiQuizDialogState extends State<AiQuizDialog> {
  final _quizService = QuizGeneratorService();
  final _supabase = Supabase.instance.client;

  Future<QuizQuestion>? _quizFuture;
  int? _selectedAnswerIndex;
  bool _isSubmitted = false;
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  void _loadQuiz() {
    setState(() {
      _quizFuture = _quizService.generateQuiz(
        widget.category,
        widget.title,
        widget.description,
      );
    });
  }

  Future<void> _submitAnswer(int index, int correctIndex) async {
    setState(() {
      _selectedAnswerIndex = index;
      _isSubmitted = true;
      _isCorrect = index == correctIndex;
    });

    if (_isCorrect) {
      // Award XP
      try {
        final user = _supabase.auth.currentUser;
        if (user != null) {
          // 1. Try RPC first
          try {
            await _supabase.rpc(
              'add_student_xp',
              params: {'user_id': user.id, 'xp_amount': 550},
            );
            print('XP awarded via RPC');
          } catch (rpcError) {
            // 2. Fallback to direct update if RPC missing (Silent fallback)
            final data = await _supabase
                .from('profiles')
                .select('xp')
                .eq('id', user.id)
                .single();
            final currentXp = (data['xp'] as num?)?.toInt() ?? 0;
            await _supabase
                .from('profiles')
                .update({'xp': currentXp + 550})
                .eq('id', user.id);
          }
        }
      } catch (e) {
        print('CRITICAL: Failed to award XP: $e');
        // Show error snackbar or indicator if crucial
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2C),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Colors.cyanAccent.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.cyanAccent.withOpacity(0.1),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            Expanded(
              child: FutureBuilder<QuizQuestion>(
                future: _quizFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return _buildLoading();
                  } else if (snapshot.hasError) {
                    return _buildError(
                      'AstraQuiz Error Report:\n${snapshot.error}'.toString(),
                    );
                  } else if (snapshot.hasData) {
                    return _buildQuizContent(snapshot.data!);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.cyanAccent.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.psychology, color: Colors.cyanAccent),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Astra AI Challenge',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Text(
                'Win 550 XP!',
                style: GoogleFonts.poppins(
                  color: Colors.cyanAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: Colors.white54),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Colors.cyanAccent),
          const SizedBox(height: 20),
          Text(
                'AstraQuiz is generating a tricky question...',
                style: GoogleFonts.poppins(color: Colors.white70),
              )
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(duration: 2.seconds),
          Text(
            'Analyzing: ${widget.title}',
            style: GoogleFonts.poppins(color: Colors.white38, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 40),
            const SizedBox(height: 10),
            Text(
              'AI Generation Failed',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              error,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadQuiz,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyanAccent,
              ),
              child: const Text(
                'Try Again',
                style: TextStyle(color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizContent(QuizQuestion question) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question.question,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          ...List.generate(question.options.length, (index) {
            final isSelected = _selectedAnswerIndex == index;
            final isCorrectAnswer = index == question.correctAnswerIndex;

            Color borderColor = Colors.white12;
            Color bgColor = Colors.transparent;

            if (_isSubmitted) {
              if (isCorrectAnswer) {
                borderColor = Colors.greenAccent;
                bgColor = Colors.greenAccent.withOpacity(0.1);
              } else if (isSelected && !isCorrectAnswer) {
                borderColor = Colors.redAccent;
                bgColor = Colors.redAccent.withOpacity(0.1);
              }
            } else if (isSelected) {
              borderColor = Colors.cyanAccent;
              bgColor = Colors.cyanAccent.withOpacity(0.1);
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: _isSubmitted
                    ? null
                    : () => _submitAnswer(index, question.correctAnswerIndex),
                child: AnimatedContainer(
                  duration: 300.ms,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: bgColor,
                    border: Border.all(color: borderColor),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _isSubmitted && isCorrectAnswer
                                ? Colors.greenAccent
                                : (_isSubmitted && isSelected
                                      ? Colors.redAccent
                                      : Colors.white24),
                            width: 2,
                          ),
                          color: _isSubmitted && isCorrectAnswer
                              ? Colors.greenAccent
                              : null,
                        ),
                        child: _isSubmitted && isCorrectAnswer
                            ? const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.black,
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          question.options[index],
                          style: GoogleFonts.poppins(color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          if (_isSubmitted) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isCorrect
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isCorrect ? Colors.greenAccent : Colors.redAccent,
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _isCorrect ? Icons.celebration : Icons.info_outline,
                        color: _isCorrect
                            ? Colors.greenAccent
                            : Colors.redAccent,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _isCorrect ? 'Correct! +550 XP' : 'Incorrect',
                        style: GoogleFonts.poppins(
                          color: _isCorrect
                              ? Colors.greenAccent
                              : Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    question.explanation,
                    style: GoogleFonts.poppins(
                      color: Colors.white60,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn().slideY(begin: 0.2, end: 0),

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isCorrect
                      ? Colors.greenAccent
                      : Colors.grey.shade800,
                  foregroundColor: _isCorrect ? Colors.black : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Close'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
