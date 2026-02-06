import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glass_kit/glass_kit.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:studdyappv2/features/video_tasks/data/models/video_task_model.dart';
import 'package:studdyappv2/features/profile/presentation/providers/user_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class VideoPlayerScreen extends ConsumerStatefulWidget {
  final VideoTask task;
  const VideoPlayerScreen({super.key, required this.task});

  @override
  ConsumerState<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends ConsumerState<VideoPlayerScreen> {
  bool _hasLaunched = false;

  @override
  void initState() {
    super.initState();
    // Auto-launch the video when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _launchVideo();
    });
  }

  Future<void> _launchVideo() async {
    final urlString = widget.task.videoUrl;
    if (urlString.isEmpty) return;

    // Sanitize URL
    String cleanUrl = urlString.trim();
    // Remove potential copy-paste artifacts or redundant query params if specific cleanup is needed
    // For now, trimming and ensuring it starts with http/https is basic sanitization.

    final Uri? uri = Uri.tryParse(cleanUrl);

    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      setState(() {
        _hasLaunched = true;
      });
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Could not launch video URL"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleTaskCompletion() async {
    if (widget.task.isCompleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You already completed this task!")),
      );
      context.pop();
      return;
    }

    final updatedTask = widget.task.copyWith(isCompleted: true);

    try {
      // Update in Supabase
      await Supabase.instance.client
          .from('video_tasks')
          .update({'isCompleted': true})
          .eq('id', widget.task.id!);

      // Add XP
      await ref.read(userNotifierProvider.notifier).addXp(widget.task.xpReward);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text("Task Completed! +${widget.task.xpReward} XP"),
          ),
        );

        context.pop(updatedTask);
      }
    } catch (e) {
      print('Error completing task: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text("Failed to complete task: $e"),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.task.title),
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Video Thumbnail / Launch Area
            AspectRatio(
              aspectRatio: 16 / 9,
              child: InkWell(
                onTap: _launchVideo,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.play_circle_fill,
                        size: 64,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Watch on YouTube",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              "Mission Objective",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Watch the video to understand the topic. Return here to claim your reward. ${widget.task.description}",
              style: const TextStyle(color: Colors.white70),
            ),
            const Spacer(),

            // Action Button
            // Allow completion if video has been launched or already completed
            if (_hasLaunched || widget.task.isCompleted)
              ElevatedButton.icon(
                onPressed: _handleTaskCompletion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.task.isCompleted
                      ? Colors.grey
                      : Theme.of(context).primaryColor,
                  padding: const EdgeInsets.all(16),
                ),
                icon: Icon(widget.task.isCompleted ? Icons.check : Icons.star),
                label: Text(
                  widget.task.isCompleted
                      ? "Completed"
                      : "Claim ${widget.task.xpReward} XP",
                ),
              )
            else
              GlassContainer.clearGlass(
                height: 60,
                width: double.infinity,
                borderRadius: BorderRadius.circular(12),
                child: const Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.touch_app, color: Colors.white54),
                      SizedBox(width: 8),
                      Text(
                        "Tap video above to start",
                        style: TextStyle(color: Colors.white54),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
