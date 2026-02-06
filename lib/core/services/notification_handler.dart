import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:studdyappv2/core/services/notification_service.dart';
import 'package:flutter/foundation.dart';

class NotificationHandler {
  static final NotificationHandler _instance = NotificationHandler._internal();
  factory NotificationHandler() => _instance;
  NotificationHandler._internal();

  final _supabase = Supabase.instance.client;

  void listenToNotifications() {
    // CRITICAL: Awesome Notifications ONLY work on Android/iOS Emulator or Physical Device, NOT in Web Chrome.

    _supabase
        .channel('public:notifications')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          callback: (payload) {
            final newRecord = payload.newRecord;
            debugPrint("ADA NOTIF MASUK: $newRecord");

            // UNIVERSAL BROADCAST: Trigger notification for ALL users
            NotificationService().showNotification(
              id: DateTime.now().millisecond,
              title: newRecord['title'] ?? 'Notifikasi Baru',
              body: newRecord['message'] ?? 'Ada pesan baru untukmu!',
            );
          },
        )
        .subscribe();
  }

  Future<void> cleanupExpiredSchedules() async {
    final now = DateTime.now().toIso8601String();
    debugPrint(
      "CLEANUP: Cleaning up expired schedules and notifications before $now (WIB)...",
    );

    try {
      await _supabase.from('notifications').delete().lt('created_at', now);
      await _supabase.from('school_schedule').delete().lt('deadline', now);
      debugPrint("CLEANUP: Successfully removed expired entries.");
    } catch (e) {
      debugPrint("CLEANUP ERROR: $e");
    }
  }
}
