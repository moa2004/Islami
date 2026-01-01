import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_service.dart';

class PrayerTimeService {
  static const List<String> prayerNames = [
    'الفجر',
    'الشروق',
    'الظهر',
    'العصر',
    'المغرب',
    'العشاء',
  ];

  static Future<Map<String, DateTime>> getPrayerTimes() async {
    final position = await _getCurrentPosition();
    final coordinates = Coordinates(position.latitude, position.longitude);

    final params = CalculationMethod.egyptian.getParameters();
    params.madhab = Madhab.shafi;

    final prayerTimes = PrayerTimes.today(coordinates, params);

    return {
      'الفجر': prayerTimes.fajr,
      'الشروق': prayerTimes.sunrise,
      'الظهر': prayerTimes.dhuhr,
      'العصر': prayerTimes.asr,
      'المغرب': prayerTimes.maghrib,
      'العشاء': prayerTimes.isha,
    };
  }

  static Future<void> scheduleAllPrayerNotifications() async {
    final prayerTimes = await getPrayerTimes();

    int notificationId = 100;
    for (final entry in prayerTimes.entries) {
      if (entry.key != 'الشروق') {
        await NotificationService.scheduleAdhanNotification(
          id: notificationId++,
          prayerName: entry.key,
          prayerTime: entry.value,
        );
      }
    }

    // Schedule Duha prayer notification
    // Duha time: midpoint between (sunrise + 15min) and (dhuhr - 15min)
    final sunrise = prayerTimes['الشروق']!;
    final dhuhr = prayerTimes['الظهر']!;
    final duhaStart = sunrise.add(const Duration(minutes: 15));
    final duhaEnd = dhuhr.subtract(const Duration(minutes: 15));
    final duhaMidpoint = duhaStart.add(
      Duration(
          milliseconds:
              (duhaEnd.difference(duhaStart).inMilliseconds / 2).round()),
    );

    await NotificationService.scheduleDuhaNotification(duhaTime: duhaMidpoint);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_scheduled', DateTime.now().toIso8601String());
  }

  static Future<Map<String, dynamic>> getNextPrayer() async {
    final prayerTimes = await getPrayerTimes();
    final now = DateTime.now();

    for (final entry in prayerTimes.entries) {
      if (entry.value.isAfter(now)) {
        return {
          'name': entry.key,
          'time': entry.value,
          'remaining': entry.value.difference(now),
        };
      }
    }

    return {
      'name': 'الفجر',
      'time': prayerTimes['الفجر']!.add(const Duration(days: 1)),
      'remaining':
          prayerTimes['الفجر']!.add(const Duration(days: 1)).difference(now),
    };
  }

  static Future<double> getQiblaDirection() async {
    final position = await _getCurrentPosition();
    final coordinates = Coordinates(position.latitude, position.longitude);
    final qibla = Qibla(coordinates);
    return qibla.direction;
  }

  static Future<Position> _getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  static Future<bool> needsRescheduling() async {
    final prefs = await SharedPreferences.getInstance();
    final lastScheduled = prefs.getString('last_scheduled');

    if (lastScheduled == null) return true;

    final lastDate = DateTime.parse(lastScheduled);
    final now = DateTime.now();

    return now.day != lastDate.day ||
        now.month != lastDate.month ||
        now.year != lastDate.year;
  }
}
