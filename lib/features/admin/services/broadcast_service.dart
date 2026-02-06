import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:studdyappv2/core/services/notification_service.dart';
import 'package:flutter/foundation.dart';

class BroadcastService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final NotificationService _notificationService = NotificationService();

  // Listen for new announcements (For all users)
  void subscribeToBroadcasts() {
    _supabase
        .from('announcements')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .limit(1)
        .listen((List<Map<String, dynamic>> data) {
          if (data.isNotEmpty) {
            final latest = data.first;
            final createdAt = DateTime.parse(latest['created_at']);

            // Simple check to avoid showing old announcements on startup
            // Ideally track 'last_seen_announcement_id' locally, but for now check if recent (e.g., last 5 mins)
            // Or rely on Realtime 'INSERT' event explicitly.
          }
        });

    // Better: Listen to INSERT events directly
    _supabase
        .channel('public:announcements')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'announcements',
          callback: (payload) {
            debugPrint('New announcement received: ${payload.newRecord}');
            final newRecord = payload.newRecord;
            final title = newRecord['title'] as String?;
            final message = newRecord['message'] as String?;

            if (title != null && message != null) {
              _notificationService.showBroadcastNotification(title, message);
            }
          },
        )
        .subscribe();
  }

  // Send Broadcast (For Admin Only)
  Future<void> sendBroadcast(String title, String message) async {
    try {
      await _supabase.from('announcements').insert({
        'title': title,
        'message': message,
        'created_at': DateTime.now().toIso8601String(),
        'sender_id': _supabase.auth.currentUser?.id,
      });
      debugPrint("Broadcast sent successfully");
    } catch (e) {
      debugPrint("Error sending broadcast: $e");
      rethrow;
    }
  }
}
