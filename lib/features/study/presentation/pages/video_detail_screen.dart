import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class VideoDetailScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> subject;

  const VideoDetailScreen({super.key, required this.subject});

  @override
  ConsumerState<VideoDetailScreen> createState() => _VideoDetailScreenState();
}

class _VideoDetailScreenState extends ConsumerState<VideoDetailScreen> {
  late YoutubePlayerController _controller;
  final TextEditingController _commentController = TextEditingController();

  // Playlist State
  List<String> _videoIds = [];
  int _currentIndex = 0;

  // Mock comments
  final List<Map<String, String>> _comments = [];

  @override
  void initState() {
    super.initState();
    _parseVideoUrls();
    _initializePlayer();
  }

  void _parseVideoUrls() {
    final rawUrls = widget.subject['video_url'] as String? ?? '';
    if (rawUrls.isEmpty) {
      _videoIds = ['dQw4w9WgXcQ']; // Fallback
    } else {
      // Split by comma and clean up
      _videoIds = rawUrls
          .split(',')
          .map((url) {
            final trim = url.trim();
            String? id = YoutubePlayerController.convertUrlToId(trim);

            // Clean up any remaining query parameters
            if (id != null && id.contains('?')) {
              id = id.split('?')[0];
            }
            if (id != null && id.contains('&')) {
              id = id.split('&')[0];
            }

            return id ?? trim;
          })
          .where((id) => id.isNotEmpty)
          .toList();

      if (_videoIds.isEmpty) {
        _videoIds = ['dQw4w9WgXcQ'];
      }
    }
  }

  void _initializePlayer() {
    _controller = YoutubePlayerController.fromVideoId(
      videoId: _videoIds[_currentIndex],
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        mute: false,
      ),
    );
  }

  void _changeVideo(int index) {
    if (index < 0 || index >= _videoIds.length) return;
    setState(() {
      _currentIndex = index;
      _controller.loadVideoById(videoId: _videoIds[_currentIndex]);
    });
  }

  @override
  void dispose() {
    _controller.close();
    _commentController.dispose();
    super.dispose();
  }

  void _postComment() {
    if (_commentController.text.trim().isEmpty) return;
    setState(() {
      _comments.insert(0, {
        "user": "Me",
        "text": _commentController.text,
        "time": "Just now",
      });
      _commentController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerScaffold(
      controller: _controller,
      aspectRatio: 16 / 9,
      builder: (context, player) {
        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            title: Text(
              widget.subject['name'] as String,
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Column(
            children: [
              // 1. Video Player Area (iframe compatible)
              Container(color: Colors.black, child: player),

              // 2. Playlist & Content
              Expanded(
                child: ListView(
                  children: [
                    // Playlist Section (Horizontal)
                    if (_videoIds.length > 1) ...[
                      Container(
                        height: 50,
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          itemCount: _videoIds.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final isPlaying = index == _currentIndex;
                            return GestureDetector(
                              onTap: () => _changeVideo(index),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isPlaying
                                      ? Colors.blueAccent
                                      : Colors.white10,
                                  borderRadius: BorderRadius.circular(20),
                                  border: isPlaying
                                      ? Border.all(color: Colors.blue, width: 2)
                                      : null,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  "Part ${index + 1}",
                                  style: GoogleFonts.poppins(
                                    color: isPlaying
                                        ? Colors.white
                                        : Colors.white70,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const Divider(color: Colors.white10, height: 1),
                    ],

                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title & Actions
                          Text(
                            "Materi: ${widget.subject['name']}",
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Video Bagian ${_currentIndex + 1} dari ${_videoIds.length}",
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.blueAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.subject['description'] ??
                                widget.subject['summary'] ??
                                "Video ini menjelaskan konsep dasar yang sangat penting untuk dipahami sebelum melangkah ke materi tingkat lanjut. Pastikan mencatat poin-poin penting!",
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Colors.white70,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Divider(color: Colors.white24),
                          const SizedBox(height: 16),

                          // Comments Section
                          Text(
                            "Diskusi & Pertanyaan",
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Comment Input
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _commentController,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    hintText: "Tulis pertanyaan...",
                                    hintStyle: const TextStyle(
                                      color: Colors.white38,
                                    ),
                                    filled: true,
                                    fillColor: Colors.white10,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(25),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 10,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: _postComment,
                                icon: const Icon(Icons.send_rounded),
                                color: Colors.blueAccent,
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          // Comment List
                          if (_comments.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20),
                                child: Text(
                                  "Belum ada diskusi.",
                                  style: TextStyle(color: Colors.white38),
                                ),
                              ),
                            )
                          else
                            ..._comments.map(
                              (comment) => _buildCommentItem(comment),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCommentItem(Map<String, String> comment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.blueAccent.withValues(alpha: 0.2),
            child: Text(
              comment['user']![0],
              style: const TextStyle(
                color: Colors.blueAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment['user']!,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      comment['time']!,
                      style: const TextStyle(
                        color: Colors.white24,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment['text']!,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
