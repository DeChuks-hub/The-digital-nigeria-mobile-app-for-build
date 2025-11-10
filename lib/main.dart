// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:pay_with_paystack/pay_with_paystack.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Screens
import 'screens/splash_screen.dart';
import 'screens/login_screen_qr_only.dart';
import 'screens/terms_screen.dart';
import 'screens/home_screen.dart';
import 'screens/agenda_screen.dart';
import 'screens/speakers_screen.dart';
import 'screens/networking_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';

// Layout / Theme
import 'widgets/app_layout.dart'; // <- Make sure this file exports a widget named `AppLayout`
import 'theme/app_theme.dart';

// --- Globals
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();
final PusherChannelsFlutter pusher = PusherChannelsFlutter.getInstance();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load .env if present
  try {
    await dotenv.load(fileName: ".env");
  } catch (_) {}

  // Timezone db for scheduled & accurate notifications
  tz.initializeTimeZones();

  // Local notifications (Android + iOS)
  await _initializeLocalNotifications();

  // Persisted flag for terms
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final bool hasAgreedToTerms = prefs.getBool('agreed_to_terms') ?? false;

  // Push / realtime (no-ops on web)
  await _initializeOneSignal();
  await _initializePusher();

  runApp(MyApp(hasAgreedToTerms: hasAgreedToTerms));
}

// -------------------- Notifications setup --------------------

Future<void> _initializeLocalNotifications() async {
  // ANDROID
  const AndroidInitializationSettings androidInit =
  AndroidInitializationSettings('@mipmap/ic_launcher');

  // iOS/macOS (Darwin) — flutter_local_notifications >= 17.x
  final DarwinInitializationSettings iosInit = DarwinInitializationSettings(
    // Use these instead of the removed `onDidReceiveLocalNotification`
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  final InitializationSettings initSettings = InitializationSettings(
    android: androidInit,
    iOS: iosInit,
    macOS: iosInit,
  );

  await flutterLocalNotificationsPlugin.initialize(
    initSettings,
    // New-style callback for taps on notifications
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      // TODO: Handle deep-links/navigation from a notification if you want
      // e.g., if (response.payload == 'chat') Navigator.pushNamed(context, '/notifications');
    },
  );
}

Future<void> _initializeOneSignal() async {
  if (kIsWeb) {
    debugPrint("⚠️ OneSignal: web is skipped.");
    return;
  }
  try {
    OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
    OneSignal.initialize("38d6c9bc-7998-414c-8b62-ea1b57a3c190");

    // iOS permission prompt (harmless on Android)
    OneSignal.Notifications.requestPermission(true);

    // Show your own local notification when app is foregrounded
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      event.preventDefault();
      _showLocalNotificationFromOneSignal(event.notification);
    });

    OneSignal.User.pushSubscription.addObserver((event) {
      debugPrint("📢 OneSignal token: ${event.current?.token}");
    });
  } catch (e) {
    debugPrint("❌ OneSignal init failed: $e");
  }
}

Future<void> _initializePusher() async {
  if (kIsWeb) {
    debugPrint("⚠️ Pusher: web is skipped.");
    return;
  }
  try {
    await pusher.init(
      apiKey: "817116d56fb2ff9df3d3",
      cluster: "ap2",
      onEvent: (event) {
        debugPrint("📩 Pusher event: ${event.eventName}");
        if (event.channelName.contains("chat")) {
          _showChatNotification(event.data);
        }
      },
    );
    try {
      await pusher.connect();
    } catch (_) {}
  } catch (e) {
    debugPrint("❌ Pusher init failed: $e");
  }
}

// Subscribe user to personal chat channel
Future<void> subscribeToChat(String userId) async {
  try {
    await pusher.subscribe(channelName: "chat.$userId");
    debugPrint("✅ Subscribed to chat.$userId");
  } catch (e) {
    debugPrint("❌ Pusher subscribe failed: $e");
  }
}

// -------------------- App widget --------------------

class MyApp extends StatelessWidget {
  final bool hasAgreedToTerms;
  const MyApp({super.key, required this.hasAgreedToTerms});

  @override
  Widget build(BuildContext context) {
    // You can decide initial route here using hasAgreedToTerms if you like.
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Digital Nigeria 2025',
      theme: AppTheme.lightTheme,
      home: SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreenQROnly(),
        '/terms': (context) => TermsScreen(),
        '/home': (context) => AppLayout(initialIndex: 0), // Ensure AppLayout exists
        '/agenda': (context) => AppLayout(initialIndex: 1),
        '/speakers': (context) => AppLayout(initialIndex: 2),
        '/networking': (context) => AppLayout(initialIndex: 3),
        '/notifications': (context) => AppLayout(initialIndex: 4),
        '/profile': (context) => const ProfileScreen(),
        '/settings': (context) => SettingsScreen(),
      },
    );
  }
}

// -------------------- Local notifications helpers --------------------

Future<void> _showChatNotification(String data) async {
  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'chat_notifications',
    'Chat Messages',
    importance: Importance.max,
    priority: Priority.high,
  );
  const NotificationDetails details = NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(
    1,
    "New Message",
    data,
    details,
  );
}

Future<void> _showLocalNotificationFromOneSignal(OSNotification notification) async {
  final String title = notification.title ?? "New Notification";
  final String body = notification.body ?? "You have a new notification";

  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'onesignal_channel',
    'OneSignal Notifications',
    importance: Importance.max,
    priority: Priority.high,
  );
  const NotificationDetails details = NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(0, title, body, details);
}
