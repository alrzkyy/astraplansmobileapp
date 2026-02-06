import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VideoLibraryScreen extends StatelessWidget {
  const VideoLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Dark theme
      appBar: AppBar(
        title: Text(
          "Pustaka Video",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: Supabase.instance.client
            .from('subjects')
            .stream(primaryKey: ['id'])
            .neq('video_url', 'null'), // Filter out if explicit string 'null'
        // Supabase won't let us filter real NULL easily in .stream() depending on version,
        // but we can filter in builder.
        // Note: For best results with 'neq' null in stream, usually we rely on client side filter
        // or .not('video_url', 'is', null) which is available in .select().
        // Let's use simple Stream and filter client side for robustness or .select() Future if real-time not needed.
        // Prompt said: "Smart Filtering... .not('video_url', 'is', null)"
        // Since we want dynamic, let's use a standard Future/Stream query pattern.
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.white),
              ),
            );
          }

          // Smart Client-Side Filter validation as fallback + DB filter attempt
          final subjects =
              snapshot.data?.where((s) {
                final url = s['video_url'];
                return url != null &&
                    url.toString().isNotEmpty &&
                    url.toString() != 'null';
              }).toList() ??
              [];

          if (subjects.isEmpty) {
            return const Center(
              child: Text(
                "Belum ada materi video.",
                style: TextStyle(color: Colors.white54),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.1,
            ),
            itemCount: subjects.length,
            itemBuilder: (context, index) {
              final subject = subjects[index];
              final name = subject['name'] ?? 'Materi';

              // Fallback styling based on name or random
              Color cardColor = Colors.blueAccent;
              if (name.toString().contains('Fisika'))
                cardColor = Colors.purpleAccent;
              if (name.toString().contains('Kimia'))
                cardColor = Colors.orangeAccent;
              if (name.toString().contains('Biologi'))
                cardColor = Colors.greenAccent;
              if (name.toString().contains('Sejarah')) cardColor = Colors.brown;

              return GestureDetector(
                onTap: () {
                  context.push('/video-detail', extra: subject);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: cardColor.withValues(alpha: 0.2),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.play_circle_fill_rounded,
                          color: cardColor,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          name,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Watch Now",
                        style: GoogleFonts.poppins(
                          color: Colors.white54,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
