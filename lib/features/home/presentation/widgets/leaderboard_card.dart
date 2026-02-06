import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studdyappv2/features/profile/data/models/user_profile.dart';

class LeaderboardCard extends StatelessWidget {
  const LeaderboardCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Top Students",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    IconButton(
                      onPressed: () => context.push('/leaderboard'),
                      icon: const Icon(
                        Icons.emoji_events_rounded,
                        color: Colors.amber,
                      ),
                      tooltip: "View Full Leaderboard",
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: Supabase.instance.client
                      .from('profiles')
                      .stream(primaryKey: ['id'])
                      .order('xp', ascending: false)
                      .limit(3),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      );
                    }

                    final users =
                        snapshot.data
                            ?.map((e) => UserProfile.fromJson(e))
                            .toList() ??
                        [];

                    if (users.isEmpty) {
                      return const Center(
                        child: Text(
                          "Belum ada data",
                          style: TextStyle(color: Colors.white54),
                        ),
                      );
                    }

                    return Column(
                      children: List.generate(users.length, (index) {
                        return _buildCompactRankItem(users[index], index + 1);
                      }),
                    );
                  },
                ),
                if (true) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () => context.push('/leaderboard'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white54,
                      ),
                      child: const Text("See All"),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactRankItem(UserProfile user, int rank) {
    Color rankColor = Colors.white;
    if (rank == 1) rankColor = Colors.amber;
    if (rank == 2) rankColor = Colors.grey;
    if (rank == 3) rankColor = const Color(0xFFCD7F32);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(15),
        border: rank == 1
            ? Border.all(color: Colors.amber.withValues(alpha: 0.3))
            : Border.all(color: Colors.transparent),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            alignment: Alignment.center,
            child: Text(
              "#$rank",
              style: GoogleFonts.poppins(
                color: rankColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 14,
            backgroundImage: user.avatarUrl != null
                ? NetworkImage(user.avatarUrl!)
                : null,
            backgroundColor: Colors.white10,
            child: user.avatarUrl == null
                ? Text(
                    user.fullName.isNotEmpty ? user.fullName[0] : "?",
                    style: TextStyle(color: rankColor, fontSize: 10),
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              user.fullName,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            "${user.xp} XP",
            style: GoogleFonts.poppins(
              color: Colors.cyanAccent,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
