import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:studdyappv2/features/home/data/models/subject_data.dart';
import 'package:studdyappv2/features/profile/presentation/providers/user_provider.dart';
import 'package:studdyappv2/features/home/presentation/providers/quiz_provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SubjectDetailScreen extends ConsumerStatefulWidget {
  final String subjectName;
  final Color themeColor;

  const SubjectDetailScreen({
    super.key,
    required this.subjectName,
    required this.themeColor,
  });

  @override
  ConsumerState<SubjectDetailScreen> createState() =>
      _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends ConsumerState<SubjectDetailScreen> {
  bool _isLoading = true;
  String _topic = "";
  String _content = "";

  // Quiz State
  bool _showQuiz = false;
  List<Map<String, dynamic>>? _quizList;
  int _currentQuizIndex = 0;
  int? _selectedOption;
  bool _isAnswered = false;
  int _score = 0;

  // Timer State
  Timer? _timer;
  int _secondsRemaining = 30;

  @override
  void initState() {
    super.initState();
    _loadLesson();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadLesson() async {
    // 1. Load Topic/Content from local SubjectData (still needed for lesson view)
    final subject = SubjectData.data[widget.subjectName];
    if (subject != null) {
      _topic = subject['topic'];
      _content = subject['content'];
    } else {
      _topic = "Materi Belum Tersedia";
      _content =
          "Mohon maaf, materi untuk ${widget.subjectName} sedang dalam tahap pengembangan.";
    }

    try {
      // 2. Fetch Quiz Questions from Supabase
      final repo = ref.read(quizRepositoryProvider);
      final questions = await repo.getQuestions(widget.subjectName);

      if (mounted) {
        setState(() {
          if (questions.isNotEmpty) {
            final List<Map<String, dynamic>> shuffled = List.from(questions);
            shuffled.shuffle();
            // Take 10-15 questions as requested
            _quizList = shuffled.take(15).toList();
          } else {
            // Fallback to local if Supabase empty for this subject
            if (subject != null && subject['quiz'] != null) {
              _quizList = List<Map<String, dynamic>>.from(subject['quiz']);
            }
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error in _loadLesson: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsRemaining = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
        _handleAnswer(-1); // Timeout is wrong answer
      }
    });
  }

  void _startQuiz() {
    if (_quizList != null && _quizList!.isNotEmpty) {
      setState(() {
        _showQuiz = true;
        _currentQuizIndex = 0;
        _isAnswered = false;
        _selectedOption = null;
        _score = 0;
      });
      _startTimer();
    }
  }

  void _handleAnswer(int index) {
    if (_isAnswered) return;

    _timer?.cancel();
    final currentQuiz = _quizList![_currentQuizIndex];
    final bool isCorrect = index == currentQuiz['answer_index'];

    setState(() {
      _selectedOption = index;
      _isAnswered = true;
      if (isCorrect) {
        _score++;
        // Use userNotifierProvider to update XP in profile repository
        ref
            .read(userNotifierProvider.notifier)
            .addXp(1); // +10 XP (Notifier multiplies by 10)
      }
    });

    _showExplanationBottomSheet(
      isCorrect,
      currentQuiz['explanation'] ?? "Tidak ada penjelasan tambahan.",
    );
  }

  void _showExplanationBottomSheet(bool isCorrect, String explanation) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCorrect ? Icons.check_circle : Icons.cancel,
                  color: isCorrect ? Colors.green : Colors.red,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Text(
                  isCorrect ? "Jawaban Benar! 🎉" : "Yah, Salah! ❌",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              "Penjelasan:",
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white54,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              explanation,
              style: GoogleFonts.inter(
                color: Colors.white70,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _nextQuestion();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.themeColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text("Lanjut ke Soal Berikutnya"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _nextQuestion() {
    if (_currentQuizIndex < _quizList!.length - 1) {
      setState(() {
        _currentQuizIndex++;
        _isAnswered = false;
        _selectedOption = null;
        _secondsRemaining = 30;
      });
      _startTimer();
    } else {
      _finishQuiz();
    }
  }

  Future<void> _finishQuiz() async {
    // Award bonus XP for finishing
    ref.read(userNotifierProvider.notifier).addXp(1); // Small bonus

    // Save to Supabase via QuizRepository
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId != null) {
      final repo = ref.read(quizRepositoryProvider);
      await repo.saveQuizHistory(
        userId: userId,
        subject: widget.subjectName,
        score: _score,
        totalQuestions: _quizList?.length ?? 0,
        xpEarned: (_score * 10) + 10,
      );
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
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          "Skor Kamu: $_score / ${_quizList!.length}\nSemua XP berhasil disinkronkan ke profil kamu, Bre!",
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text("Mantap!"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: widget.themeColor,
        title: Text(
          widget.subjectName,
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
      ),
      // ... (Rest of UI similar to previous attempt, ensuring no invalid tokens)
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!_showQuiz) _buildLessonView() else _buildQuizView(),
                ],
              ),
            ),
    );
  }

  Widget _buildLessonView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _topic,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(16),
          ),
          child: MarkdownBody(
            data: _content,
            styleSheet: MarkdownStyleSheet(
              p: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
                height: 1.5,
              ),
              strong: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.psychology),
            label: const Text("Start Critical Thinking Quiz"),
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.themeColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            onPressed: _startQuiz,
          ),
        ),
      ],
    );
  }

  Widget _buildQuizView() {
    if (_quizList == null || _currentQuizIndex >= _quizList!.length)
      return const SizedBox();

    final currentQuiz = _quizList![_currentQuizIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Challenge Kuis",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: widget.themeColor,
                  ),
                ),
                Text(
                  "Soal ${_currentQuizIndex + 1} / ${_quizList!.length}",
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _secondsRemaining < 10
                    ? Colors.red.withOpacity(0.2)
                    : Colors.white10,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _secondsRemaining < 10 ? Colors.red : Colors.white24,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.timer,
                    color: _secondsRemaining < 10 ? Colors.red : Colors.white70,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "$_secondsRemaining s",
                    style: GoogleFonts.firaCode(
                      color: _secondsRemaining < 10 ? Colors.red : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white10),
          ),
          child: Text(
            currentQuiz['question'],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 30),
        ...List.generate(currentQuiz['options'].length, (index) {
          final option = currentQuiz['options'][index];
          final isSelected = _selectedOption == index;
          final isCorrect = index == currentQuiz['answer_index'];

          Color borderColor = Colors.white10;
          Color bgColor = const Color(0xFF1E1E1E);
          Widget? trailing;

          if (_isAnswered) {
            if (isCorrect) {
              borderColor = Colors.green;
              bgColor = Colors.green.withValues(alpha: 0.1);
              trailing = const Icon(Icons.check_circle, color: Colors.green);
            } else if (isSelected) {
              borderColor = Colors.red;
              bgColor = Colors.red.withValues(alpha: 0.1);
              trailing = const Icon(Icons.cancel, color: Colors.red);
            }
          } else if (isSelected) {
            borderColor = widget.themeColor;
          }

          Widget optionWidget = GestureDetector(
            onTap: () => _handleAnswer(index),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor, width: 2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      option,
                      style: TextStyle(
                        color: isSelected && !_isAnswered
                            ? widget.themeColor
                            : Colors.white,
                        fontSize: 16,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  if (trailing != null) trailing,
                ],
              ),
            ),
          );

          if (_isAnswered && isSelected && !isCorrect) {
            return ShakeX(child: optionWidget);
          }
          if (_isAnswered && isCorrect) {
            return Pulse(child: optionWidget);
          }

          return optionWidget;
        }),
      ],
    );
  }
}
