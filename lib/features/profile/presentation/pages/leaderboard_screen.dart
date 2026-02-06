import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studdyappv2/features/profile/data/models/user_profile.dart';
import 'package:studdyappv2/features/profile/presentation/providers/user_provider.dart';

class LeaderboardScreen extends ConsumerStatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  late Future<List<UserProfile>> _leaderboardFuture;

  @override
  void initState() {
    super.initState();
    _leaderboardFuture = _fetchLeaderboard();
  }

  Future<List<UserProfile>> _fetchLeaderboard() async {
    final repo = ref.read(userRepositoryProvider);
    return await repo.getLeaderboard();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(userNotifierProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          "Leaderboard",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0F0F), Color(0xFF1A1A2E), Color(0xFF0F0F0F)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: FutureBuilder<List<UserProfile>>(
          future: _leaderboardFuture,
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

            final users = snapshot.data ?? [];
            if (users.isEmpty) {
              return const Center(
                child: Text(
                  "No champions yet.",
                  style: TextStyle(color: Colors.white54),
                ),
              );
            }

            // Top 3
            final top3 = users.take(3).toList();
            // Rest
            final rest = users.skip(3).toList();

            return Stack(
              children: [
                // Ambient Light
                Positioned(
                  top: -100,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 400,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          Colors.blueAccent.withValues(alpha: 0.2),
                          Colors.transparent,
                        ],
                        radius: 1.5,
                      ),
                    ),
                  ),
                ),

                Column(
                  children: [
                    const SizedBox(height: 100), // AppBar comp
                    // Podium
                    if (top3.isNotEmpty)
                      SizedBox(
                        height: 280,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            // 2nd Place
                            if (top3.length > 1)
                              Positioned(
                                left: 20,
                                bottom: 20,
                                child: _buildPodiumUser(
                                  top3[1],
                                  2,
                                  Colors.grey,
                                  height: 180,
                                ),
                              ),
                            // 3rd Place
                            if (top3.length > 2)
                              Positioned(
                                right: 20,
                                bottom: 20,
                                child: _buildPodiumUser(
                                  top3[2],
                                  3,
                                  const Color(0xFFCD7F32),
                                  height: 160,
                                ),
                              ),
                            // 1st Place (Last to be on top Z-index)
                            Positioned(
                              bottom: 50,
                              child: _buildPodiumUser(
                                top3[0],
                                1,
                                Colors.amber,
                                height: 220,
                                isWinner: true,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // List
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        itemCount: rest.length,
                        itemBuilder: (context, index) {
                          final user = rest[index];
                          final rank = index + 4;
                          final isMe = user.id == currentUser?.id;

                          return _buildListUser(user, rank, isMe);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPodiumUser(
    UserProfile user,
    int rank,
    Color color, {
    required double height,
    bool isWinner = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isWinner)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Icon(
              Icons.emoji_events_rounded,
              color: Colors.amber,
              size: 32,
            ),
          ),
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: isWinner ? 100 : 80,
              height: isWinner ? 100 : 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.4),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: CircleAvatar(
                backgroundImage: user.avatarUrl != null
                    ? NetworkImage(user.avatarUrl!)
                    : null,
                backgroundColor: Colors.black,
                child: user.avatarUrl == null
                    ? Text(
                        user.fullName.isNotEmpty
                            ? user.fullName[0].toUpperCase()
                            : "?",
                        style: TextStyle(
                          color: color,
                          fontSize: isWinner ? 24 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
            ),
            Positioned(
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "$rank",
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          user.fullName,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: isWinner ? 16 : 13,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          "${user.xp} XP",
          style: GoogleFonts.poppins(
            color: color.withValues(alpha: 0.8),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        // Podium Base Visualization
        Container(
          margin: const EdgeInsets.only(top: 8),
          width: isWinner ? 100 : 80,
          height: height - (isWinner ? 140 : 120), // Adjust dynamic height
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withValues(alpha: 0.3), Colors.transparent],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          ),
        ),
      ],
    );
  }

  Widget _buildListUser(UserProfile user, int rank, bool isMe) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: isMe
            ? Border.all(color: Colors.purpleAccent, width: 2)
            : Border.all(color: Colors.white.withValues(alpha: 0.05)),
        color: isMe ? Colors.purple.withValues(alpha: 0.1) : Colors.transparent,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white.withValues(alpha: 0.05),
            child: Row(
              children: [
                Text(
                  "$rank",
                  style: GoogleFonts.poppins(
                    color: Colors.white54,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 16),
                CircleAvatar(
                  radius: 20,
                  backgroundImage: user.avatarUrl != null
                      ? NetworkImage(user.avatarUrl!)
                      : null,
                  backgroundColor: Colors.white10,
                  child: user.avatarUrl == null
                      ? Text(
                          user.fullName.isNotEmpty
                              ? user.fullName[0].toUpperCase()
                              : '?',
                          style: const TextStyle(color: Colors.white),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.fullName,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        "Level ${user.level}",
                        style: const TextStyle(
                          color: Colors.white30,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  "${user.xp} XP",
                  style: GoogleFonts.poppins(
                    color: Colors.cyanAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
