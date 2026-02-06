import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:glass_kit/glass_kit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:studdyappv2/core/services/notification_service.dart';

class NavigationWrapper extends ConsumerStatefulWidget {
  final Widget child;
  const NavigationWrapper({super.key, required this.child});

  @override
  ConsumerState<NavigationWrapper> createState() => _NavigationWrapperState();
}

class _NavigationWrapperState extends ConsumerState<NavigationWrapper> {
  RealtimeChannel? _announcementChannel;

  @override
  void initState() {
    super.initState();
    _subscribeToAnnouncements();
  }

  void _subscribeToAnnouncements() {
    _announcementChannel = Supabase.instance.client
        .channel('public:announcements')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'announcements',
          callback: (payload) {
            final data = payload.newRecord;
            NotificationService().showBroadcastNotification(
              data['title'] ?? 'New Announcement',
              data['message'] ?? '',
            );
          },
        )
        .subscribe();
  }

  @override
  void dispose() {
    _announcementChannel?.unsubscribe();
    super.dispose();
  }

  int _getSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/ai-mentor')) return 1;
    if (location.startsWith('/history')) return 2;
    if (location.startsWith('/profile') ||
        location.startsWith('/settings') ||
        location.startsWith('/personal-info') ||
        location.startsWith('/leaderboard'))
      return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/ai-mentor');
        break;
      case 2:
        context.go('/history');
        break;
      case 3:
        context.go('/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final int currentIndex = _getSelectedIndex(context);

    return Scaffold(
      extendBody: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: widget.child,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: GlassContainer.clearGlass(
            height: 70,
            width: double.infinity,
            borderRadius: BorderRadius.circular(30),
            borderColor: Colors.white.withValues(alpha: 0.2),
            blur: 20,
            gradient: LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.15),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: currentIndex,
              onTap: (index) => _onItemTapped(index, context),
              backgroundColor: Colors.transparent,
              type: BottomNavigationBarType.fixed,
              elevation: 0,
              selectedItemColor: Theme.of(context).primaryColor,
              unselectedItemColor:
                  Theme.of(context).brightness == Brightness.dark
                  ? Colors.white60
                  : Colors.black45,
              showUnselectedLabels: true,
              selectedLabelStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: const TextStyle(fontSize: 11),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.psychology_rounded),
                  label: 'ASTRAPLAN AI',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.history_rounded),
                  label: 'History',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
