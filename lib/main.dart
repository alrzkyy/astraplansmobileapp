import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:studdyappv2/config/router/app_router.dart';
import 'package:studdyappv2/core/theme/app_theme.dart';
import 'package:studdyappv2/core/theme/theme_provider.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:studdyappv2/core/services/notification_service.dart';
import 'package:studdyappv2/core/services/notification_handler.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: ".env");

  // Initialize Supabase
  try {
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL'] ?? '',
      anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
    );
  } catch (e) {
    debugPrint('Supabase initialization failed: $e');
  }

  // Initialize OneSignal (Safe initialization for Web/Mobile)
  try {
    if (!kIsWeb) {
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
      OneSignal.initialize("c3dc71b9-aa35-4ec9-9e7c-f5a9c8785a3c");
      OneSignal.Notifications.requestPermission(true);

      OneSignal.Notifications.addForegroundWillDisplayListener((event) {
        debugPrint('Foreground notification: ${event.notification.title}');
      });
    }
  } catch (e) {
    debugPrint('OneSignal initialization failed: $e');
  }

  // Initialize Timezone
  tz.initializeTimeZones();
  try {
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta')); // GMT+7
  } catch (e) {
    debugPrint('Timezone initialization failed: $e');
  }

  // Initialize Local Notifications (Only after Supabase)
  try {
    await NotificationService().initialize();
    // Start listening to realtime notifications
    NotificationHandler().listenToNotifications();
  } catch (e) {
    debugPrint('NotificationService initialization failed: $e');
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeProvider);

    return MaterialApp.router(
      title: 'AstraPlan',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
