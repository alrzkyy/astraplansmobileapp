import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:studdyappv2/features/profile/presentation/providers/user_provider.dart';

class SequenceGamePage extends ConsumerStatefulWidget {
  final String subject;
  const SequenceGamePage({super.key, this.subject = 'General'});

  @override
  ConsumerState<SequenceGamePage> createState() => _SequenceGamePageState();
}

class _SequenceGamePageState extends ConsumerState<SequenceGamePage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSequenceData();
  }

  Future<void> _fetchSequenceData() async {
    setState(() => _isLoading = true);

    try {
      // Query with correct column mapping
      var query = _supabase
          .from('game_items')
          .select()
          .eq('game_type', 'sequence');

      if (widget.subject != 'General') {
        query = query.eq('subject_name', widget.subject);
      }

      final response = await query.order('order_index', ascending: true);

      if (response.isNotEmpty) {
        setState(() {
          _items = List<Map<String, dynamic>>.from(response);
          // Shuffle initially so player has to reorder
          _items.shuffle();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetching sequence data: $e");
      setState(() => _isLoading = false);
    }
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _items.removeAt(oldIndex);
      _items.insert(newIndex, item);
    });
  }

  Future<void> _checkSequence() async {
    bool isCorrect = true;
    for (int i = 0; i < _items.length; i++) {
      if (_items[i]['order_index'] != i) {
        isCorrect = false;
        break;
      }
    }

    if (isCorrect) {
      await ref.read(userNotifierProvider.notifier).addXp(40);
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1A1A1A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            "Urutan Benar!",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            "Kamu berhasil menyusun urutan dengan tepat! \n+40 XP",
            style: GoogleFonts.poppins(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: Text(
                "MANTAP!",
                style: GoogleFonts.poppins(
                  color: Colors.tealAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Urutan masih salah, coba lagi!",
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("Sequence Game")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.low_priority_rounded,
                size: 64,
                color: Colors.teal,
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
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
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
          "Sequence: ${widget.subject}",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              "Susun kembali item di bawah ini sesuai urutan yang benar!",
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ReorderableListView(
                onReorder: _onReorder,
                children: _items.asMap().entries.map((entry) {
                  return Card(
                    key: ValueKey(
                      entry.value['id'] ?? entry.value['left_text'],
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    color: Theme.of(context).cardColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.teal.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.drag_indicator_rounded,
                          color: Colors.tealAccent,
                        ),
                      ),
                      title: Text(
                        entry.value['left_text'] ?? "No Content",
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                      trailing: CircleAvatar(
                        radius: 12,
                        backgroundColor: Colors.white.withValues(alpha: 0.05),
                        child: Text(
                          "${entry.key + 1}",
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.tealAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _checkSequence,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  "PERIKSA URUTAN",
                  style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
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
