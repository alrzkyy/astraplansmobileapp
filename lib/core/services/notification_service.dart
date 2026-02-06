import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  SupabaseClient get _supabase => Supabase.instance.client;

  Future<void> initialize() async {
    if (kIsWeb) return;

    await AwesomeNotifications().initialize(
      // set the icon to null if you want to use the default app icon
      'resource://drawable/res_app_icon',
      [
        NotificationChannel(
          channelKey: 'astra_channel',
          channelName: 'Astra Notifications',
          channelDescription: 'Main notification channel for Astra Library',
          defaultColor: const Color(0xFF673AB7),
          importance: NotificationImportance.Max,
          channelShowBadge: true,
          vibrationPattern: lowVibrationPattern,
          playSound: true,
        ),
      ],
      debug: true,
    );

    // Request permissions
    await requestPermissions();

    // Listen for actions
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: onActionReceivedMethod,
    );
  }

  static Future<void> onActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    // Handle notification tap - redirect to NotificationScreen
    // Note: We need a context or a global key to navigate.
    // For now, let's just debug print. Refinement needed for router integration.
    debugPrint('Notification tapped: ${receivedAction.id}');
  }

  Future<void> requestPermissions() async {
    if (kIsWeb) return;
    AwesomeNotifications().isNotificationAllowed().then((isAllowed) {
      if (!isAllowed) {
        AwesomeNotifications().requestPermissionToSendNotifications();
      }
    });
  }

  // --- Supabase Notification Logic ---

  Stream<int> getUnreadCountStream() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return Stream.value(0);

    return _supabase
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map((data) => data.where((n) => n['is_read'] == false).length);
  }

  Stream<List<Map<String, dynamic>>> getNotificationsStream() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return Stream.value([]);

    return _supabase
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false);
  }

  Future<void> markAllAsRead() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);
    } catch (e) {
      debugPrint('Error marking notifications as read: $e');
    }
  }

  Future<void> scheduleDeadlineNotifications({
    required int taskId,
    required String taskTitle,
    required DateTime deadline,
  }) async {
    if (kIsWeb) return;

    final jakarta = tz.getLocation('Asia/Jakarta');
    final tz.TZDateTime scheduledTime = tz.TZDateTime.from(deadline, jakarta);
    final tz.TZDateTime nowJakarta = tz.TZDateTime.now(jakarta);

    if (scheduledTime.isBefore(nowJakarta)) {
      debugPrint("Deadline $deadline is in the past, skipping notifications.");
      return;
    }

    // 1. H-1 Jam (1 Hour Before)
    final oneHourBefore = scheduledTime.subtract(const Duration(hours: 1));
    if (oneHourBefore.isAfter(nowJakarta)) {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: taskId * 10 + 1,
          channelKey: 'astra_channel',
          title: 'Deadline Approaching! ⏳',
          body: 'Task "$taskTitle" is due in 1 hour!',
          notificationLayout: NotificationLayout.BigText,
          backgroundColor: const Color(0xFF673AB7),
        ),
        schedule: NotificationCalendar.fromDate(date: oneHourBefore),
      );
    }

    // 2. Deadline Tiba (At Deadline)
    if (scheduledTime.isAfter(nowJakarta)) {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: taskId * 10 + 2,
          channelKey: 'astra_channel',
          title: 'Deadline Reached! 🚨',
          body: 'Time is up for "$taskTitle"!',
          notificationLayout: NotificationLayout.BigText,
          backgroundColor: const Color(0xFF673AB7),
        ),
        schedule: NotificationCalendar.fromDate(date: scheduledTime),
      );
    }
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (kIsWeb) return;

    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: 'astra_channel',
        title: title,
        body: body,
        notificationLayout: NotificationLayout.BigText,
        backgroundColor: const Color(0xFF673AB7),
        payload: payload != null ? {'data': payload} : null,
      ),
    );
  }

  Future<void> showBroadcastNotification(String title, String body) async {
    await showNotification(
      id: DateTime.now().millisecond,
      title: title,
      body: body,
    );
  }

  Future<void> cancelNotifications(int taskId) async {
    await AwesomeNotifications().cancel(taskId * 10 + 1);
    await AwesomeNotifications().cancel(taskId * 10 + 2);
  }

  Future<void> sendGlobalNotification(String title, String message) async {
    final appId =
        dotenv.env['ONESIGNAL_APP_ID'] ??
        'c3dc71b9-aa35-4ec9-9e7c-f5a9c8785a3c';
    final restKey = dotenv.env['ONESIGNAL_REST_API_KEY'] ?? '';

    try {
      final response = await http.post(
        Uri.parse('https://onesignal.com/api/v1/notifications'),
        headers: {
          'Content-Type': 'application/json; charset=utf-8',
          'Authorization': 'Basic $restKey',
        },
        body: jsonEncode({
          'app_id': appId,
          'included_segments': ['All'],
          'headings': {'en': title},
          'contents': {'en': message},
        }),
      );

      if (response.statusCode != 200) {
        debugPrint('OneSignal error response: ${response.body}');
        throw Exception('Failed to send notification: ${response.body}');
      }
      debugPrint('OneSignal notification sent successfully');
    } catch (e) {
      debugPrint('Error sending global notification: $e');
      rethrow;
    }
  }
}
