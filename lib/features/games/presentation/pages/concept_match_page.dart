import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:studdyappv2/features/profile/presentation/providers/user_provider.dart';

class ConceptMatchPage extends ConsumerStatefulWidget {
  final String subject;
  const ConceptMatchPage({super.key, this.subject = 'General'});

  @override
  ConsumerState<ConceptMatchPage> createState() => _ConceptMatchPageState();
}

class _ConceptMatchPageState extends ConsumerState<ConceptMatchPage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _allPairs = [];
  List<String> _leftItems = [];
  List<String> _rightItems = [];
  Map<String, String?> _matches = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchGameData();
  }

  Future<void> _fetchGameData() async {
    setState(() => _isLoading = true);

    try {
      // Query with correct column mapping
      var query = _supabase
          .from('game_items')
          .select()
          .eq('game_type', 'match');

      if (widget.subject != 'General') {
        query = query.eq('subject_name', widget.subject);
      }

      final response = await query.limit(5);

      if (response.isNotEmpty) {
        setState(() {
          _allPairs = List<Map<String, dynamic>>.from(response);
          _setupGame();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetching game data: $e");
      setState(() => _isLoading = false);
    }
  }

  void _setupGame() {
    _leftItems = _allPairs
        .map((e) => e['left_text']?.toString() ?? '')
        .toList();
    _rightItems = _allPairs
        .map((e) => e['right_text']?.toString() ?? '')
        .toList();

    _leftItems.shuffle();
    _rightItems.shuffle();

    _matches = {};
    for (var item in _leftItems) {
      _matches[item] = null;
    }
  }

  void _checkResults() {
    int correctCount = 0;
    for (var entry in _matches.entries) {
      final pair = _allPairs.firstWhere((p) => p['left_text'] == entry.key);
      if (pair['right_text'] == entry.value) {
        correctCount++;
      }
    }

    if (correctCount == _allPairs.length && _allPairs.isNotEmpty) {
      ref.read(userNotifierProvider.notifier).addXp(40);
      _showResultDialog(
        "Luar Biasa!",
        "Kamu berhasil mencocokkan semua konsep! +40 XP",
      );
    } else {
      _showResultDialog(
        "Selesai",
        "Jawaban Benar: $correctCount/${_allPairs.length}",
      );
    }
  }

  void _showResultDialog(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          message,
          style: GoogleFonts.poppins(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(
              "OKE",
              style: GoogleFonts.poppins(
                color: Colors.indigoAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    if (_allPairs.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("Concept Match")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.explore_off_rounded,
                size: 64,
                color: Colors.indigo,
              ),
              const SizedBox(height: 16),
              Text(
                "Soal belum tersedia untuk subjek ini",
                style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                child: const Text("KEMBALI"),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Match: ${widget.subject}",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              "Tarik item dari kanan ke konsep yang sesuai di kiri!",
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: _leftItems.length,
                      itemBuilder: (context, index) {
                        final leftItem = _leftItems[index];
                        return DragTarget<String>(
                          onAcceptWithDetails: (details) {
                            setState(() {
                              _matches[leftItem] = details.data;
                            });
                          },
                          builder: (context, candidateData, rejectedData) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 15),
                              padding: const EdgeInsets.all(12),
                              height: 90,
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: candidateData.isNotEmpty
                                      ? Colors.indigoAccent
                                      : Colors.white12,
                                  width: 2,
                                ),
                                boxShadow: [
                                  if (candidateData.isNotEmpty)
                                    BoxShadow(
                                      color: Colors.indigo.withValues(
                                        alpha: 0.3,
                                      ),
                                      blurRadius: 10,
                                    ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    leftItem,
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Colors.white,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (_matches[leftItem] != null) ...[
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.indigo.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        _matches[leftItem]!,
                                        style: GoogleFonts.poppins(
                                          color: Colors.indigoAccent,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _rightItems.length,
                      itemBuilder: (context, index) {
                        final rightItem = _rightItems[index];
                        // If already matched, we could hide it or mark it, but let's keep it simple for now as drag & drop allows reuse
                        return Draggable<String>(
                          data: rightItem,
                          feedback: Material(
                            color: Colors.transparent,
                            child: Container(
                              width: 150,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.indigo.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black45,
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: Text(
                                rightItem,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          childWhenDragging: Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            padding: const EdgeInsets.all(16),
                            height: 90,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: Text(
                                rightItem,
                                style: const TextStyle(
                                  color: Colors.white24,
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 15),
                            padding: const EdgeInsets.all(16),
                            height: 90,
                            decoration: BoxDecoration(
                              color: Colors.indigo.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.indigo.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Center(
                              child: Text(
                                rightItem,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _matches.values.any((e) => e == null)
                    ? null
                    : _checkResults,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  disabledBackgroundColor: Colors.white10,
                ),
                child: Text(
                  "PERIKSA JAWABAN",
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 100), // Bottom navbar spacer
          ],
        ),
      ),
    );
  }
}
