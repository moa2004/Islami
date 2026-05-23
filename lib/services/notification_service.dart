import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tz_data.initializeTimeZones();
    try {
      final String currentTimeZone = (await FlutterTimezone.getLocalTimezone()).identifier;
      tz.setLocalLocation(tz.getLocation(currentTimeZone));
    } catch (_) {}
    
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings =
        InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  static Future<void> showTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Test Notifications',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      largeIcon: DrawableResourceAndroidBitmap('app_logo'),
    );
    const iosDetails = DarwinNotificationDetails(
        presentAlert: true, presentBadge: true, presentSound: true);
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);
    await _plugin.show(
      9999,
      'تجربة الإشعارات',
      'إذا ظهر هذا الإشعار، فالإشعارات تعمل بنجاح!',
      details,
    );
  }

  static Future<void> requestPermissions() async {
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        await androidPlugin.requestNotificationsPermission();
        await androidPlugin.requestExactAlarmsPermission();
      }

      final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (iosPlugin != null) {
        await iosPlugin.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
      }
    } catch (_) {}
  }

  static void _onNotificationTapped(NotificationResponse response) {}

  static Future<void> _schedule(
      {required int id,
      required String title,
      required String body,
      required DateTime time,
      required String channelId,
      required String channelName,
      Importance importance = Importance.max}) async {
    if (time.isBefore(DateTime.now())) return;
    final scheduledDate = tz.TZDateTime.from(time, tz.local);
    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      importance: importance,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
      icon: '@mipmap/ic_launcher',
      largeIcon: const DrawableResourceAndroidBitmap('app_logo'),
      styleInformation: BigTextStyleInformation(body, contentTitle: title),
    );
    const iosDetails = DarwinNotificationDetails(
        presentAlert: true, presentBadge: true, presentSound: true);
    final details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);
    await _plugin.zonedSchedule(id, title, body, scheduledDate, details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime);
  }

  static Future<void> scheduleAdhanNotification(
      {required int id,
      required String prayerName,
      required DateTime prayerTime}) async {
    await _schedule(
        id: id,
        title: '🕌 حان وقت $prayerName',
        body: 'حيَّ على الصلاة - حيَّ على الفلاح',
        time: prayerTime,
        channelId: 'prayer_times',
        channelName: 'مواقيت الصلاة');
  }

  static Future<void> schedulePreAdhanReminder(
      {required int id,
      required String prayerName,
      required DateTime prayerTime}) async {
    final reminderTime = prayerTime.subtract(const Duration(minutes: 15));
    await _schedule(
        id: id,
        title: '⏰ $prayerName بعد 15 دقيقة',
        body: 'استعد لصلاة $prayerName - توضأ وتهيأ',
        time: reminderTime,
        channelId: 'pre_prayer',
        channelName: 'تذكير قبل الصلاة');
  }

  static Future<void> schedulePostPrayerReminder(
      {required int id,
      required String prayerName,
      required DateTime prayerTime}) async {
    final reminderTime = prayerTime.add(const Duration(minutes: 20));
    await _schedule(
        id: id,
        title: '❓ هل صليت $prayerName؟',
        body: 'لا تؤخر صلاتك - "إن الصلاة كانت على المؤمنين كتاباً موقوتاً"',
        time: reminderTime,
        channelId: 'post_prayer',
        channelName: 'تذكير بعد الأذان');
  }

  static Future<void> scheduleDuhaNotification(
      {required DateTime duhaTime}) async {
    await _schedule(
        id: 200,
        title: '☀️ صلاة الضحى',
        body: 'لا تنسَ صلاة الضحى - أقلها ركعتان وأجرها عظيم',
        time: duhaTime,
        channelId: 'reminders',
        channelName: 'التذكيرات');
  }

  static Future<void> scheduleMorningAdhkar({required DateTime time}) async {
    await _schedule(
        id: 300,
        title: '🌅 أذكار الصباح',
        body: 'حصّن يومك بأذكار الصباح - "فاذكروني أذكركم"',
        time: time,
        channelId: 'adhkar',
        channelName: 'الأذكار');
  }

  static Future<void> scheduleEveningAdhkar({required DateTime time}) async {
    await _schedule(
        id: 301,
        title: '🌙 أذكار المساء',
        body: 'اختم يومك بأذكار المساء - حفظك الله من كل سوء',
        time: time,
        channelId: 'adhkar',
        channelName: 'الأذكار');
  }

  static Future<void> scheduleFridayKahf() async {
    final now = DateTime.now();
    var nextFriday = now;
    while (nextFriday.weekday != DateTime.friday) {
      nextFriday = nextFriday.add(const Duration(days: 1));
    }
    final kahfTime =
        DateTime(nextFriday.year, nextFriday.month, nextFriday.day, 9, 0);
    if (kahfTime.isBefore(now)) return;
    await _schedule(
        id: 400,
        title: '📖 سورة الكهف',
        body:
            'اليوم الجمعة - لا تنسَ قراءة سورة الكهف، فإن لها نوراً بين الجمعتين',
        time: kahfTime,
        channelId: 'weekly',
        channelName: 'تذكيرات أسبوعية');
  }

  static Future<void> scheduleLastThirdOfNight(
      {required DateTime fajrTime}) async {
    final now = DateTime.now();
    final maghribYesterday = DateTime(now.year, now.month, now.day - 1, 18, 30);
    final nightDuration = fajrTime.difference(maghribYesterday);
    final lastThird =
        fajrTime.subtract(Duration(minutes: nightDuration.inMinutes ~/ 3));
    if (lastThird.isBefore(now)) return;
    await _schedule(
        id: 500,
        title: '🤲 الثلث الأخير من الليل',
        body:
            'ينزل ربنا إلى السماء الدنيا فيقول: هل من سائل فأعطيه؟ هل من داعٍ فأستجيب له؟',
        time: lastThird,
        channelId: 'night_prayer',
        channelName: 'قيام الليل');
  }

  static Future<void> scheduleHourlyDhikr() async {
    final now = DateTime.now();
    final dhikrs = [
      'سبحان الله وبحمده سبحان الله العظيم',
      'لا إله إلا الله وحده لا شريك له',
      'لا حول ولا قوة إلا بالله',
      'أستغفر الله العظيم وأتوب إليه',
      'اللهم صل وسلم على نبينا محمد',
      'سبحان الله والحمد لله ولا إله إلا الله والله أكبر',
      'حسبي الله لا إله إلا هو عليه توكلت',
      'رب اغفر لي وارحمني واهدني وعافني وارزقني',
      'اللهم إنك عفو تحب العفو فاعف عني',
      'اللهم أعني على ذكرك وشكرك وحسن عبادتك',
      'يا حي يا قيوم برحمتك أستغيث',
    ];
    for (int hour = 7; hour <= 23; hour++) {
      final time = DateTime(now.year, now.month, now.day, hour, 0);
      if (time.isAfter(now)) {
        final dhikr = dhikrs[(hour) % dhikrs.length];
        await _schedule(
            id: 600 + hour,
            title: '💚 ذكر الله',
            body: dhikr,
            time: time,
            channelId: 'hourly_dhikr',
            channelName: 'ذكر كل ساعة',
            importance: Importance.max);
      }
    }
  }

  static Future<void> cancelAllNotifications() async =>
      await _plugin.cancelAll();
  static Future<void> cancelNotification(int id) async =>
      await _plugin.cancel(id);
}
