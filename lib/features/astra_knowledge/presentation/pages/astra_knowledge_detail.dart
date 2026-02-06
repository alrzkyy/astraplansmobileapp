import 'package:flutter/material.dart';

import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:studdyappv2/core/utils/youtube_utils.dart';
import 'package:studdyappv2/features/astra_knowledge/presentation/widgets/ai_quiz_dialog.dart';

class AstraKnowledgeDetail extends StatefulWidget {
  final String category;

  const AstraKnowledgeDetail({super.key, required this.category});

  @override
  State<AstraKnowledgeDetail> createState() => _AstraKnowledgeDetailState();
}

class _AstraKnowledgeDetailState extends State<AstraKnowledgeDetail> {
  final _supabase = Supabase.instance.client;

  Future<void> _playVideo(String videoUrl, String dbId) async {
    final videoId = YoutubeUtils.getCleanId(videoUrl);

    if (videoId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Video URL corrupted or invalid')),
        );
      }
      return;
    }

    final Uri url = Uri.parse('https://www.youtube.com/watch?v=$videoId');

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(url, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not launch YouTube: $e')));
      }
    }
  }

  Future<void> _openQuiz(String title, String description) async {
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (context) => AiQuizDialog(
        title: title,
        description: description,
        category: widget.category,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101014),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101014),
        centerTitle: true,
        title: Text(
          widget.category,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: _buildVideoList(),
      ),
    );
  }

  Widget _buildVideoList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _supabase
          .from('subjects')
          .select()
          .ilike('category', '%${widget.category}%') // Dynamic Text Search
          .order('name', ascending: true),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.cyanAccent),
          );
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error fetching data:\n${snapshot.error}',
              style: GoogleFonts.poppins(color: Colors.redAccent),
              textAlign: TextAlign.center,
            ),
          );
        }

        final videos = snapshot.data ?? [];

        if (videos.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.search_off_rounded,
                  size: 64,
                  color: Colors.white24,
                ),
                const SizedBox(height: 16),
                Text(
                  'Belum ada materi untuk "${widget.category}"',
                  style: GoogleFonts.poppins(color: Colors.white38),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    setState(() {});
                  },
                  child: const Text("Coba Refresh"),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: videos.length,
          itemBuilder: (context, index) {
            final video = videos[index];
            return _buildVideoItem(video);
          },
        );
      },
    );
  }

  Widget _buildVideoItem(Map<String, dynamic> video) {
    final title = video['name'] as String? ?? 'Restricted Data';
    // MAPPING FIX: Use 'summary' instead of 'description', but provide fallback
    String summary = video['summary'] as String? ?? '';
    if (summary.trim().isEmpty || summary == 'null') {
      summary = video['description'] as String? ?? '';
    }

    // Fallback logic for UI
    if (summary.trim().isEmpty || summary == 'null') {
      summary =
          'Materi ini membahas tentang $title. Pelajari video ini untuk mendapatkan poin XP!';
    }

    final videoUrl = video['video_url'] as String? ?? '';
    final id = video['id'].toString();
    final ytId = YoutubeUtils.getCleanId(videoUrl);

    return Container(
      key: ValueKey(id), // Added ValueKey for better rendering performance
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C), // Dark card
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // VIDEO THUMBNAIL AREA (Always launches externally)
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: ytId != null
                  ? GestureDetector(
                      onTap: () => _playVideo(videoUrl, id),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            'https://img.youtube.com/vi/$ytId/maxresdefault.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => Image.network(
                              'https://img.youtube.com/vi/$ytId/hqdefault.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                          Container(
                            color: Colors.black.withValues(alpha: 0.3),
                            child: Center(
                              child: Container(
                                height: 50,
                                width: 50,
                                decoration: BoxDecoration(
                                  color: Colors.cyanAccent.withValues(
                                    alpha: 0.9,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.play_arrow,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : _buildCorruptedPlaceholder(),
            ),
          ),

          // INFO & ACTION AREA
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.cyanAccent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.cyanAccent.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.bolt,
                            size: 12,
                            color: Colors.cyanAccent,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '+550 XP',
                            style: GoogleFonts.poppins(
                              color: Colors.cyanAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),

                // QUIZ ACTION BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _openQuiz(title, summary);
                    },
                    icon: const Icon(Icons.psychology, size: 18),
                    label: const Text('AMBIL TANTANGAN'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.cyanAccent,
                      shadowColor: Colors.transparent,
                      side: const BorderSide(
                        color: Colors.cyanAccent,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorruptedPlaceholder() {
    return Container(
      color: const Color(0xFF0F0F0F),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 40),
          const SizedBox(height: 8),
          Text(
            'VIDEO DATA CORRUPTED',
            style: GoogleFonts.robotoMono(
              color: Colors.redAccent,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          Text(
            'Source not found',
            style: GoogleFonts.poppins(color: Colors.white30, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
