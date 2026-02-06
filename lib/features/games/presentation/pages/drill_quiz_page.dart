import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:studdyappv2/features/profile/presentation/providers/user_provider.dart';

class DrillQuizPage extends ConsumerStatefulWidget {
  final String subject;
  const DrillQuizPage({super.key, this.subject = 'General'});

  @override
  ConsumerState<DrillQuizPage> createState() => _DrillQuizPageState();
}

class _DrillQuizPageState extends ConsumerState<DrillQuizPage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _questions = [];
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _showExplanation = false;
  int? _selectedOption;
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    _fetchQuestions();
  }

  Future<void> _fetchQuestions() async {
    try {
      var query = _supabase.from('studdy_quiz_questions').select();

      if (widget.subject != 'General') {
        query = query.eq('subject', widget.subject);
      }

      final response = await query.limit(5);

      if (response.isNotEmpty) {
        setState(() {
          _questions = List<Map<String, dynamic>>.from(response);
          _questions.shuffle();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetching questions: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _checkAnswer(int index) async {
    if (_showExplanation) return;

    final correctAns = _questions[_currentIndex]['correct_answer'];
    // In case correct_answer is stored as text rather than index
    bool correct = false;
    if (correctAns is int) {
      correct = index == correctAns;
    } else if (correctAns is String) {
      // Comparison if it's the actual option text
      correct = _questions[_currentIndex]['options'][index] == correctAns;
    }

    setState(() {
      _selectedOption = index;
      _isCorrect = correct;
      _showExplanation = true;
    });

    if (correct) {
      await ref.read(userNotifierProvider.notifier).addXp(20);
    }
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _showExplanation = false;
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("Drill Quiz")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.hourglass_empty_rounded,
                size: 64,
                color: Colors.orange,
              ),
              const SizedBox(height: 16),
              Text(
                "Materi latihan untuk topik ${widget.subject} sedang disiapkan!",
                style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("KEMBALI"),
              ),
            ],
          ),
        ),
      );
    }

    final question = _questions[_currentIndex];
    final options = List<String>.from(question['options']);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Drill: ${widget.subject}",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(
                value: (_currentIndex + 1) / _questions.length,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
              ),
              const SizedBox(height: 20),
              Text(
                "Question ${_currentIndex + 1}/${_questions.length}",
                style: GoogleFonts.poppins(
                  color: Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                question['question'],
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 30),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final correctAns = question['correct_answer'];
                  bool isThisCorrect = false;
                  if (correctAns is int)
                    isThisCorrect = index == correctAns;
                  else if (correctAns is String)
                    isThisCorrect = options[index] == correctAns;

                  final isSelected = _selectedOption == index;

                  Color cardColor = Theme.of(context).cardColor;
                  if (_showExplanation) {
                    if (isThisCorrect)
                      cardColor = Colors.green.withValues(alpha: 0.2);
                    else if (isSelected)
                      cardColor = Colors.red.withValues(alpha: 0.2);
                  }

                  return GestureDetector(
                    onTap: () => _checkAnswer(index),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? Colors.orange : Colors.white10,
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 15,
                            backgroundColor: isSelected
                                ? Colors.orange
                                : Colors.white10,
                            child: Text(
                              String.fromCharCode(65 + index),
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.white70,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Text(
                              options[index],
                              style: GoogleFonts.poppins(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              if (_showExplanation) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.orange.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _isCorrect
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: _isCorrect ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isCorrect ? "Jawaban Benar!" : "Jawaban Salah",
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              color: _isCorrect ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Penjelasan:",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        question['explanation'] ??
                            "Tidak ada penjelasan tambahan.",
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _nextQuestion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _currentIndex == _questions.length - 1
                          ? "SELESAI"
                          : "SOAL BERIKUTNYA",
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
