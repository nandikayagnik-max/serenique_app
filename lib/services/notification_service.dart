import 'dart:math';
import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Timer for testing frequent notifications
  Timer? _testTimer;

  final List<String> affirmations = [
    "You are capable of amazing things.",
    "Your potential is limitless.",
    "You are deserving of happiness and success.",
    "Every day is a new opportunity to grow.",
    "You radiate positivity and light.",
    "Believe in yourself and all that you are.",
    "You are strong, resilient, and brave."
  ];

  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    final InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);
    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  // Request notification permissions
  Future<bool> requestPermissions() async {
    final plugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final granted = await plugin?.requestNotificationsPermission();
    return granted ?? false;
  }

  // Start scheduled notifications with frequency
  Future<void> scheduleRecurringNotifications({
    required Duration frequency, // e.g., Duration(hours: 3)
    String taskName = 'affirmation_notifications',
  }) async {
    // Cancel any existing scheduled task first
    await Workmanager().cancelByUniqueName(taskName);
    
    // Schedule new recurring task
    await Workmanager().registerPeriodicTask(
      taskName,
      taskName,
      frequency: frequency,
      constraints: Constraints(
        networkType: NetworkType.notRequired,
        requiresBatteryNotLow: false,
        requiresCharging: false,
        requiresDeviceIdle: false,
        requiresStorageNotLow: false,
      ),
    );
  }

  // Stop all scheduled notifications
  Future<void> stopScheduledNotifications() async {
    await Workmanager().cancelAll();
    await flutterLocalNotificationsPlugin.cancelAll();
    stopTestNotifications(); // Also stop test notifications
  }

  // Quick setup methods for different frequencies
  Future<void> startDailyNotifications() async {
    await scheduleRecurringNotifications(
      frequency: const Duration(hours: 24),
      taskName: 'daily_affirmations',
    );
  }

  Future<void> startHourlyNotifications() async {
    await scheduleRecurringNotifications(
      frequency: const Duration(hours: 1),
      taskName: 'hourly_affirmations',
    );
  }

  Future<void> start3HourlyNotifications() async {
    await scheduleRecurringNotifications(
      frequency: const Duration(hours: 3),
      taskName: '3hourly_affirmations',
    );
  }

  // ===== TESTING METHODS =====
  // These methods are for testing only - they work while app is in foreground
  
  /// Start test notifications every 10 seconds (TESTING ONLY - works in foreground)
  void startTestNotifications({Duration interval = const Duration(seconds: 10)}) {
    stopTestNotifications(); // Stop any existing test timer
    
    _testTimer = Timer.periodic(interval, (timer) async {
      await showAffirmationNotification();
      print('Test notification sent at ${DateTime.now()}');
    });
    
    print('Started test notifications every ${interval.inSeconds} seconds');
  }

  /// Stop test notifications
  void stopTestNotifications() {
    _testTimer?.cancel();
    _testTimer = null;
    print('Stopped test notifications');
  }

  /// Quick 10-second test method
  void start10SecondTest() {
    startTestNotifications(interval: const Duration(seconds: 10));
  }

  /// Check if test notifications are running
  bool get isTestRunning => _testTimer?.isActive ?? false;

  String _getRandomAffirmation() {
    final random = Random();
    return affirmations[random.nextInt(affirmations.length)];
  }

  // This is the simple, one-time notification method that our background task will call.
  Future<void> showAffirmationNotification() async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'affirmation_channel',
      'Affirmations',
      channelDescription: 'Channel for positive affirmations',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails platformDetails =
        NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(
      0,
      'A positive thought for you',
      _getRandomAffirmation(),
      platformDetails,
    );
  }
}