import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:studdyappv2/features/profile/presentation/providers/user_provider.dart';
import 'package:studdyappv2/features/home/presentation/widgets/leaderboard_card.dart';
import 'package:studdyappv2/features/home/presentation/widgets/school_task_widget.dart';
import 'package:studdyappv2/features/home/presentation/widgets/user_rank_badge.dart';
import 'package:studdyappv2/features/chemistry_lab/presentation/widgets/periodic_quest_section.dart';
import 'package:studdyappv2/core/utils/role_style_helper.dart';

import 'package:studdyappv2/core/services/notification_service.dart';

import 'package:studdyappv2/core/services/notification_handler.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  final _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    // Run cleanup on app open
    NotificationHandler().cleanupExpiredSchedules();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userNotifierProvider);
    final fullName = user?.fullName ?? "Student";

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // 1. Sliver AppBar with Header
          SliverAppBar(
            expandedHeight: 260,
            floating: true,
            pinned: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF1A1A1A), // Deep Charcoal
                      Colors.black,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _supabase
                      .from('profiles')
                      .stream(primaryKey: ['id'])
                      .eq('id', _supabase.auth.currentUser?.id ?? ''),
                  builder: (context, snapshot) {
                    final profileData = snapshot.data?.firstOrNull;
                    final role = profileData?['role'] as String? ?? 'Student';
                    final isOwner = role == 'Owner' || role == 'Admin';
                    final displayName = profileData?['full_name'] ?? fullName;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Selamat Belajar,",
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: Colors.white54,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      displayName,
                                      style: GoogleFonts.poppins(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    UserRankBadge(role: role),
                                  ],
                                ),
                              ],
                            ),
                            const Spacer(),
                            // Notification Badge
                            StreamBuilder<int>(
                              stream: NotificationService()
                                  .getUnreadCountStream(),
                              builder: (context, snapshot) {
                                final count = snapshot.data ?? 0;
                                return Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    IconButton(
                                      onPressed: () =>
                                          context.push('/notifications'),
                                      icon: const Icon(
                                        Icons.notifications_none_rounded,
                                        color: Colors.white,
                                        size: 28,
                                      ),
                                    ),
                                    if (count > 0)
                                      Positioned(
                                        right: 8,
                                        top: 8,
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                          constraints: const BoxConstraints(
                                            minWidth: 16,
                                            minHeight: 16,
                                          ),
                                          child: Text(
                                            '$count',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => context.go('/profile'),
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: RoleStyleHelper.getProfileBorder(
                                  role,
                                ),
                                child: CircleAvatar(
                                  radius: 28,
                                  backgroundColor: Theme.of(context).cardColor,
                                  backgroundImage: user?.avatarUrl != null
                                      ? NetworkImage(user!.avatarUrl!)
                                      : null,
                                  child: user?.avatarUrl == null
                                      ? Text(
                                          displayName.isNotEmpty
                                              ? displayName[0].toUpperCase()
                                              : '?',
                                          style: GoogleFonts.poppins(
                                            color: Colors.blueAccent,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 20,
                                          ),
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Admin Panel Button (Owner Only)
                        if (isOwner) ...[
                          const SizedBox(height: 20),
                          GestureDetector(
                            onTap: () => context.push('/admin'),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.grey.shade900, Colors.black],
                                ),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.1),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.admin_panel_settings_rounded,
                                    color: Colors.white70,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "ACCESS ADMIN PANEL",
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ),

          // 2. Real-time Level & XP Progress
          SliverToBoxAdapter(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _supabase
                  .from('profiles')
                  .stream(primaryKey: ['id'])
                  .eq('id', _supabase.auth.currentUser?.id ?? ''),
              builder: (context, snapshot) {
                final userData = snapshot.data?.firstOrNull;
                final xp = userData?['xp'] ?? user?.xp ?? 0;
                final level = (xp / 100).floor() + 1;
                final progress = (xp % 100) / 100.0;

                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF6A11CB).withValues(alpha: 0.2),
                          const Color(0xFF2575FC).withValues(alpha: 0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6A11CB).withValues(alpha: 0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Level $level",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 22,
                                  ),
                                ),
                                Text(
                                  "Hampir naik level! 🔥",
                                  style: GoogleFonts.poppins(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Text(
                                "XP: $xp / ${(level * 100)}",
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 12,
                            backgroundColor: Colors.white10,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.blueAccent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // 3. Staggered Dashboard (Dynamic & Responsive)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _supabase
                    .from('school_schedule')
                    .stream(primaryKey: ['id'])
                    .eq('user_id', _supabase.auth.currentUser?.id ?? ''),
                builder: (context, taskSnapshot) {
                  final hasTasks =
                      taskSnapshot.hasData && taskSnapshot.data!.isNotEmpty;

                  return StaggeredGrid.count(
                    crossAxisCount: 4,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    children: [
                      // School Task Widget - Expands if data exists
                      StaggeredGridTile.count(
                        crossAxisCellCount: 4,
                        mainAxisCellCount: hasTasks ? 3.2 : 1.5,
                        child: const SchoolTaskWidget(),
                      ),

                      // Stat Cards
                      StaggeredGridTile.count(
                        crossAxisCellCount: 2,
                        mainAxisCellCount: 2,
                        child: _buildStatCard(
                          "Study Time",
                          "${user?.studyHours ?? 0}h",
                          Icons.timer_rounded,
                          Colors.teal,
                        ),
                      ),
                      StaggeredGridTile.count(
                        crossAxisCellCount: 2,
                        mainAxisCellCount: 2,
                        child: _buildStatCard(
                          "Streak",
                          "${user?.streak ?? 0}d",
                          Icons.local_fire_department_rounded,
                          Colors.orange,
                        ),
                      ),

                      // Study Games Section
                      const StaggeredGridTile.count(
                        crossAxisCellCount: 4,
                        mainAxisCellCount: 1.8,
                        child: _StudyGamesSection(),
                      ),

                      // Chemistry Lab Section
                      const StaggeredGridTile.count(
                        crossAxisCellCount: 4,
                        mainAxisCellCount: 6,
                        child: PeriodicQuestSection(),
                      ),

                      // Leaderboard Card - Professional List
                      const StaggeredGridTile.count(
                        crossAxisCellCount: 4,
                        mainAxisCellCount: 4,
                        child: LeaderboardCard(),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          // 4. Subjects
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 30, 20, 100),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          "Astra Knowledge",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/astra-knowledge'),
                        child: Text(
                          "See All",
                          style: GoogleFonts.poppins(
                            color: Colors.blueAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  StreamBuilder<List<Map<String, dynamic>>>(
                    stream: _supabase
                        .from('subjects')
                        .stream(primaryKey: ['id'])
                        .order('category', ascending: true),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final data = snapshot.data ?? [];
                      // Get unique categories and filter out unwanted "Sains"
                      final categories = data
                          .map((e) => e['category'] as String?)
                          .whereType<String>()
                          .where((cat) => cat.trim().toLowerCase() != 'sains')
                          .toSet()
                          .toList();

                      if (categories.isEmpty) {
                        return Center(
                          child: Text(
                            "Belum ada kategori materi",
                            style: GoogleFonts.poppins(color: Colors.white38),
                          ),
                        );
                      }

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 0.9,
                            ),
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final imagePath = _getCategoryImagePath(category);

                          return _buildSubjectCard(
                            category,
                            imagePath,
                            Colors.blueAccent,
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _getCategoryImagePath(String category) {
    final lowerCat = category.trim().toLowerCase();

    if (lowerCat.contains('matematika') || lowerCat.contains('mathematics')) {
      return 'assets/images/1.jpg';
    } else if (lowerCat.contains('sejarah') || lowerCat.contains('history')) {
      return 'assets/images/2.jpg';
    } else if (lowerCat.contains('fisika') || lowerCat.contains('physics')) {
      return 'assets/images/3.jpg';
    } else if (lowerCat.contains('kimia') || lowerCat.contains('chemistry')) {
      return 'assets/images/4.jpg';
    } else if (lowerCat.contains('english') || lowerCat.contains('inggris')) {
      return 'assets/images/5.jpg';
    } else if (lowerCat.contains('japan') || lowerCat.contains('jepang')) {
      return 'assets/images/6.jpg';
    }

    // Fallback based on name-based hash to keep it consistent for the same category name
    // Avoid using hashCode directly if possible across runs, but for now this is the dynamic logic
    final index = lowerCat.length % 6;
    return 'assets/images/${index + 1}.jpg';
  }

  Widget _buildSubjectCard(String title, String imagePath, Color color) {
    return GestureDetector(
      onTap: () {
        context.push('/astra-knowledge/detail?category=$title');
      },
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (ctx, _, __) => Container(
                  color: color.withValues(alpha: 0.2),
                  child: Center(
                    child: Icon(Icons.book, color: color, size: 40),
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.9),
                    ],
                    stops: const [0.5, 1.0],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudyGamesSection extends StatelessWidget {
  const _StudyGamesSection();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "STUDY GAMES",
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white70 : Colors.black54,
                letterSpacing: 1.2,
              ),
            ),
            Icon(
              Icons.extension_rounded,
              size: 18,
              color: Theme.of(context).primaryColor,
            ),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildGameTile(
                context,
                "Drill Quiz",
                "Practice & Learn",
                Icons.quiz_rounded,
                Colors.orange,
                '/games/drill?subject=General',
              ),
              const SizedBox(width: 12),
              _buildGameTile(
                context,
                "Concept Match",
                "Drag & Drop",
                Icons.alt_route_rounded,
                Colors.indigo,
                '/games/match?subject=General',
              ),
              const SizedBox(width: 12),
              _buildGameTile(
                context,
                "Sequence",
                "Order the Flow",
                Icons.reorder_rounded,
                Colors.teal,
                '/games/sequence?subject=General',
              ),
              const SizedBox(width: 12),
              _buildGameTile(
                context,
                "Astra Library",
                "World of Books",
                Icons.menu_book_rounded,
                Colors.purpleAccent,
                '/library?title=Astra Philosophy',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGameTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    String route,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => context.push(route),
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: isDark ? Colors.white54 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
