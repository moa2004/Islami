import 'dart:ui';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    tzdata.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      announcement: true,
      criticalAlert: true,
    );

    FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
  }

  static Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    await showNotification(
      title: message.notification?.title ?? 'Muslim Guide',
      body: message.notification?.body ?? '',
    );
  }

  static void _handleForegroundMessage(RemoteMessage message) {
    showNotification(
      title: message.notification?.title ?? 'Muslim Guide',
      body: message.notification?.body ?? '',
    );
  }

  static void _onNotificationTapped(NotificationResponse response) {}

  static Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'muslim_guide_channel',
      'Muslim Guide',
      channelDescription: 'تنبيهات مواقيت الصلاة والأذكار',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF10B981),
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }

  static Future<void> scheduleAdhanNotification({
    required int id,
    required String prayerName,
    required DateTime prayerTime,
    String? adhanSound,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      'adhan_channel',
      'الأذان',
      channelDescription: 'تنبيهات الأذان ومواقيت الصلاة',
      importance: Importance.max,
      priority: Priority.max,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFF10B981),
      enableVibration: true,
      playSound: true,
      sound: adhanSound != null
          ? RawResourceAndroidNotificationSound(adhanSound)
          : null,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      id,
      'حان وقت $prayerName',
      'حيَّ على الصلاة 🕌',
      tz.TZDateTime.from(prayerTime, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> scheduleDailyAdhkar({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'adhkar_channel',
      'الأذكار',
      channelDescription: 'تذكير بأذكار الصباح والمساء',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF10B981),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Schedule daily Duha prayer notification
  /// Duha prayer time is between sunrise + 15min and before Dhuhr
  /// We'll schedule it at a fixed time provided by caller (calculated from prayer times)
  static Future<void> scheduleDuhaNotification({
    required DateTime duhaTime,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'duha_channel',
      'صلاة الضحى',
      channelDescription: 'تذكير بصلاة الضحى وفضلها',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFFF59E0B), // Amber color for Duha (sun)
      enableVibration: true,
      playSound: true,
      styleInformation: BigTextStyleInformation(
        'صلاة الضحى سنة مؤكدة عن النبي ﷺ\n\n'
        '✨ من صلى الضحى ركعتين لم يُكتب من الغافلين\n'
        '✨ من صلى أربعاً كُتب من العابدين\n'
        '✨ من صلى ستاً كُفي ذلك اليوم\n'
        '✨ من صلى ثمانياً كُتب من القانتين\n'
        '✨ من صلى اثنتي عشرة بنى الله له بيتاً في الجنة',
        contentTitle: '🌅 حان وقت صلاة الضحى',
        summaryText: 'سنة مؤكدة',
      ),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      999, // Unique ID for Duha notification
      '🌅 حان وقت صلاة الضحى',
      'صلاة الضحى سنة مؤكدة - من صلى اثنتي عشرة ركعة بنى الله له بيتاً في الجنة',
      tz.TZDateTime.from(duhaTime, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
