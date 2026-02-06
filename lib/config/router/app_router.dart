import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:studdyappv2/features/home/presentation/widgets/navigation_wrapper.dart';
import 'package:studdyappv2/features/admin/presentation/pages/admin_panel.dart';
import 'package:studdyappv2/features/games/presentation/pages/drill_quiz_page.dart';
import 'package:studdyappv2/features/games/presentation/pages/concept_match_page.dart';
import 'package:studdyappv2/features/games/presentation/pages/sequence_game_page.dart';
import 'package:studdyappv2/features/study/presentation/pages/video_library_screen.dart';
import 'package:studdyappv2/features/study/presentation/pages/video_detail_screen.dart';
import 'package:studdyappv2/features/video_tasks/presentation/pages/video_task_list_screen.dart';
import 'package:studdyappv2/features/video_tasks/presentation/pages/video_player_screen.dart';
import 'package:studdyappv2/features/video_tasks/data/models/video_task_model.dart';
import 'package:studdyappv2/features/home/presentation/pages/quiz_screen.dart';
import 'package:studdyappv2/features/auth/presentation/pages/login_screen.dart';
import 'package:studdyappv2/features/auth/presentation/pages/register_screen.dart';
import 'package:studdyappv2/features/auth/presentation/pages/splash_screen.dart';
import 'package:studdyappv2/features/profile/presentation/providers/user_provider.dart';
import 'package:studdyappv2/features/profile/presentation/pages/settings_screen.dart';
import 'package:studdyappv2/features/profile/presentation/pages/personal_info_screen.dart';
import 'package:studdyappv2/features/profile/presentation/pages/leaderboard_screen.dart';
import 'package:studdyappv2/features/home/presentation/pages/home_screen.dart';
import 'package:studdyappv2/features/ai_mentor/presentation/pages/ai_mentor_screen.dart';
import 'package:studdyappv2/features/history/presentation/pages/history_view.dart';
import 'package:studdyappv2/features/profile/presentation/pages/profile_screen.dart';
import 'package:studdyappv2/features/astra_knowledge/presentation/pages/astra_knowledge_category_page.dart';
import 'package:studdyappv2/features/astra_knowledge/presentation/pages/astra_knowledge_detail.dart';
import 'package:studdyappv2/features/home/presentation/pages/notification_screen.dart';
import 'package:studdyappv2/screens/astra_library_reader.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  // Only rebuild router if user login status changes (null to non-null or vice versa)
  ref.watch(userNotifierProvider.select((user) => user == null));

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/splash'),
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // SHELL ROUTE FOR BOTTOM NAV
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return NavigationWrapper(child: child);
        },
        routes: [
          GoRoute(path: '/home', builder: (context, state) => const HomeView()),
          GoRoute(
            path: '/ai-mentor',
            builder: (context, state) => const AiMentorView(),
          ),
          GoRoute(
            path: '/history',
            builder: (context, state) => const HistoryView(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileView(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
          GoRoute(
            path: '/personal-info',
            builder: (context, state) => const PersonalInfoScreen(),
          ),
          GoRoute(
            path: '/leaderboard',
            builder: (context, state) => const LeaderboardScreen(),
          ),
          // Nested routes
          GoRoute(
            path: '/admin',
            builder: (context, state) => const AdminPanel(),
            redirect: (context, state) async {
              final user = Supabase.instance.client.auth.currentUser;
              if (user == null) return '/login';

              final data = await Supabase.instance.client
                  .from('profiles')
                  .select('role')
                  .eq('id', user.id)
                  .single();

              final role = data['role'] as String? ?? 'Student';
              if (role != 'Owner') {
                return '/home'; // Redirect unauthorized users
              }
              return null;
            },
          ),
          GoRoute(
            path: '/games/drill',
            builder: (context, state) {
              final subject = state.uri.queryParameters['subject'] ?? 'General';
              return DrillQuizPage(subject: subject);
            },
          ),
          GoRoute(
            path: '/games/match',
            builder: (context, state) {
              final subject = state.uri.queryParameters['subject'] ?? 'General';
              return ConceptMatchPage(subject: subject);
            },
          ),
          GoRoute(
            path: '/games/sequence',
            builder: (context, state) {
              final subject = state.uri.queryParameters['subject'] ?? 'General';
              return SequenceGamePage(subject: subject);
            },
          ),
          GoRoute(
            path: '/video-tasks',
            builder: (context, state) => const VideoTaskListScreen(),
          ),
          GoRoute(
            path: '/video-library',
            builder: (context, state) => const VideoLibraryScreen(),
          ),
          GoRoute(
            path: '/video-player',
            builder: (context, state) {
              final task = state.extra as VideoTask;
              return VideoPlayerScreen(task: task);
            },
          ),
          GoRoute(
            path: '/video-detail',
            builder: (context, state) {
              final subject = state.extra as Map<String, dynamic>;
              return VideoDetailScreen(subject: subject);
            },
          ),
          GoRoute(
            path: '/quiz',
            builder: (context, state) => const QuizScreen(subject: "General"),
          ),
          GoRoute(
            path: '/history',
            builder: (context, state) => const HistoryView(),
          ),
          GoRoute(
            path: '/astra-knowledge',
            builder: (context, state) => const AstraKnowledgeCategoryPage(),
          ),
          GoRoute(
            path: '/astra-knowledge/detail',
            builder: (context, state) {
              final category =
                  state.uri.queryParameters['category'] ?? 'General';
              return AstraKnowledgeDetail(category: category);
            },
          ),
          GoRoute(
            path: '/library',
            builder: (context, state) {
              final title =
                  state.uri.queryParameters['title'] ?? 'The Great Gatsby';
              return AstraLibraryReader(bookTitle: title);
            },
          ),
          GoRoute(
            path: '/notifications',
            builder: (context, state) => const NotificationScreen(),
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      if (state.uri.toString() == '/splash') return null;
      // Ideally check if user is logged in here
      return null;
    },
  );
});
