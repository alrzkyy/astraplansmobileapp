import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:studdyappv2/features/profile/presentation/providers/user_provider.dart';
import 'package:studdyappv2/core/utils/role_style_helper.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userNotifierProvider);

    // Derived Logic for Level and Rank
    final xp = user?.xp ?? 0;
    final level = (xp / 100).floor() + 1;
    final nextLevelXp = level * 100;
    final progress = (xp % 100) / 100;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 60, 20, 100),
        child: Column(
          children: [
            // 1. Header with Profile Pic & Info
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: RoleStyleHelper.getProfileBorder(
                    user?.roleString ?? 'Student',
                  ),
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: const Color(0xFF1E1E1E),
                    backgroundImage: user?.avatarUrl != null
                        ? NetworkImage(user!.avatarUrl!)
                        : null,
                    child: user?.avatarUrl == null
                        ? Text(
                            user?.fullName.isNotEmpty == true
                                ? user!.fullName[0].toUpperCase()
                                : '?',
                            style: GoogleFonts.poppins(
                              fontSize: 28,
                              color: Colors.blueAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? "Guest User",
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${user?.roleString.toUpperCase() ?? 'STUDENT'} • ${user?.email ?? 'No Email'}",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.white54,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      // XP Badge with Glass effect
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.blueAccent.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.flash_on,
                              color: Colors.amber,
                              size: 14,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "$xp XP",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // 2. Stats Dashboard (Grid)
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    "Rank",
                    user?.roleString.toUpperCase() ?? "STUDENT",
                    Icons.emoji_events_rounded,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildStatCard(
                    context,
                    "Level",
                    "$level",
                    Icons.keyboard_double_arrow_up_rounded,
                    Colors.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    "Study Time",
                    "${user?.studyHours ?? 0}h",
                    Icons.timer_rounded,
                    Colors.teal,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildStatCard(
                    context,
                    "Streak",
                    "${user?.streak ?? 0} Days",
                    Icons.local_fire_department_rounded,
                    Colors.redAccent,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // 3. Level Progress
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Level Progress",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "${(progress * 100).toInt()}%",
                      style: const TextStyle(color: Colors.white54),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.white10,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.blueAccent,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  "$xp / $nextLevelXp XP to Level ${level + 1}",
                  style: const TextStyle(color: Colors.white30, fontSize: 11),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // 4. Menu Options
            Text(
              "Account",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 15),
            _buildProfileOption(
              Icons.history_rounded,
              "Learning History",
              subtitle: "View your past lessons and scores",
              onTap: () => context.push('/history'),
            ),
            _buildProfileOption(
              Icons.person_outline,
              "Personal Info",
              onTap: () => context.go('/personal-info'),
            ),
            _buildProfileOption(
              Icons.settings_outlined,
              "Settings",
              onTap: () => context.go('/settings'),
            ),

            if (user?.role.isAdmin ?? false) ...[
              const SizedBox(height: 30),
              Text(
                "Admin Actions",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 15),
              _buildProfileOption(
                Icons.admin_panel_settings_rounded,
                "Admin Panel",
                subtitle: "Broadcast announcements & manage app",
                onTap: () => context.push('/admin'),
              ),
            ],

            const SizedBox(height: 30),

            // 5. Logout
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ref.read(userNotifierProvider.notifier).logout();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
                  foregroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Colors.redAccent, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.logout),
                label: const Text(
                  "Log Out",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 40),

            // 6. Follow Developer Section
            Text(
              "Follow Developer",
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildSocialIcon(
                  context,
                  FontAwesomeIcons.instagram,
                  "https://instagram.com/alrzkyy11_",
                  const Color(0xFFE4405F), // IG Pink
                ),
                const SizedBox(width: 25),
                _buildSocialIcon(
                  context,
                  FontAwesomeIcons.tiktok,
                  "https://tiktok.com/@alrzkyy11_",
                  Colors.white, // TikTok style
                ),
                const SizedBox(width: 25),
                _buildSocialIcon(
                  context,
                  FontAwesomeIcons.xTwitter,
                  "https://x.com/Alrzkyy1_",
                  Colors.white, // X style
                ),
              ],
            ),
            const SizedBox(height: 30),

            // 7. App Credit
            Text(
              "Developed by alrzkyy",
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.white24,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              constSpacer(),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            title,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // Helper widget to avoid Spacer() taking full width in non-expanded row
  Widget constSpacer() => const SizedBox(width: 8);

  Widget _buildProfileOption(
    IconData icon,
    String title, {
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.white70),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: const TextStyle(color: Colors.white30, fontSize: 12),
              )
            : null,
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Colors.white24,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSocialIcon(
    BuildContext context,
    IconData icon,
    String url,
    Color color,
  ) {
    return InkWell(
      onTap: () => _launchURL(context, url),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: FaIcon(icon, color: color, size: 24),
      ),
    );
  }

  Future<void> _launchURL(BuildContext context, String urlString) async {
    try {
      if (urlString.contains('instagram.com')) {
        final username = urlString
            .split('/')
            .last
            .replaceAll('_', '')
            .replaceAll('?', '');
        final nativeUrl = "instagram://user?username=$username";
        final webUrl = urlString; // "https://www.instagram.com/$username";

        final nativeUri = Uri.parse(nativeUrl);
        final webUri = Uri.parse(webUrl);

        try {
          if (await canLaunchUrl(nativeUri)) {
            await launchUrl(nativeUri, mode: LaunchMode.externalApplication);
          } else {
            // Force external non-browser to try and trigger app handling if possible, or fallback to browser
            await launchUrl(
              webUri,
              mode: LaunchMode.externalNonBrowserApplication,
            );
          }
        } catch (e) {
          // Fallback to standard external application (usually browser)
          await launchUrl(webUri, mode: LaunchMode.externalApplication);
        }
        return;
      }

      Uri url = Uri.parse(urlString);

      // Smart deep linking for other social media apps (kept from previous implementation)
      if (urlString.contains('tiktok.com')) {
        // Try TikTok app first
        final username = urlString.split('@').last;
        final appUrl = Uri.parse('snssdk1233://user/profile/$username');

        if (await canLaunchUrl(appUrl)) {
          await launchUrl(appUrl, mode: LaunchMode.externalApplication);
          return;
        }
      } else if (urlString.contains('x.com') ||
          urlString.contains('twitter.com')) {
        // Try Twitter/X app first
        final username = urlString.split('/').last;
        final appUrl = Uri.parse('twitter://user?screen_name=$username');

        if (await canLaunchUrl(appUrl)) {
          await launchUrl(appUrl, mode: LaunchMode.externalApplication);
          return;
        }
      }

      // Fallback: Open in external browser
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        // Last resort: platform default
        await launchUrl(url, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      debugPrint("Error launching URL: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Could not launch link: $e")));
      }
    }
  }
}
