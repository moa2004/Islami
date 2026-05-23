import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'storage_service.dart';
import 'notification_service.dart';

class PrayerService {
  static const List<String> prayerNames = [
    'الفجر',
    'الشروق',
    'الظهر',
    'العصر',
    'المغرب',
    'العشاء',
  ];

  static CalculationParameters _getCalculationParams(String? countryCode) {
    CalculationParameters params;
    switch (countryCode?.toUpperCase()) {
      case 'EG':
        params = CalculationMethod.egyptian.getParameters();
        break;
      case 'SA':
      case 'BH':
      case 'YE':
      case 'OM':
        params = CalculationMethod.umm_al_qura.getParameters();
        break;
      case 'AE':
        params = CalculationMethod.dubai.getParameters();
        break;
      case 'KW':
        params = CalculationMethod.kuwait.getParameters();
        break;
      case 'QA':
        params = CalculationMethod.qatar.getParameters();
        break;
      case 'SG':
      case 'MY':
      case 'ID':
        params = CalculationMethod.singapore.getParameters();
        break;
      case 'TR':
        params = CalculationMethod.turkey.getParameters();
        break;
      case 'US':
      case 'CA':
        params = CalculationMethod.north_america.getParameters();
        break;
      case 'PK':
      case 'IN':
      case 'BD':
      case 'AF':
        params = CalculationMethod.karachi.getParameters();
        break;
      default:
        params = CalculationMethod.muslim_world_league.getParameters();
    }

    final madhab = StorageService.madhab;
    params.madhab = madhab == 'hanafi' ? Madhab.hanafi : Madhab.shafi;
    return params;
  }

  static Future<Map<String, DateTime>> getPrayerTimes({
    double? lat,
    double? lng,
  }) async {
    double latitude;
    double longitude;

    if (lat != null && lng != null) {
      latitude = lat;
      longitude = lng;
    } else {
      final position = await _getCurrentPosition();
      latitude = position.latitude;
      longitude = position.longitude;
    }

    final countryCode = StorageService.savedCountryCode;
    final coordinates = Coordinates(latitude, longitude);
    final params = _getCalculationParams(countryCode);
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
    if (!StorageService.notificationsEnabled) return;

    final prayerTimes = await getPrayerTimes();
    await NotificationService.cancelAllNotifications();

    int notificationId = 100;
    for (final entry in prayerTimes.entries) {
      if (entry.key != 'الشروق') {
        if (entry.value.isAfter(DateTime.now())) {
          await NotificationService.scheduleAdhanNotification(id: notificationId++, prayerName: entry.key, prayerTime: entry.value);
          if (StorageService.getBool('preAdhan', true)) {
            await NotificationService.schedulePreAdhanReminder(id: notificationId++, prayerName: entry.key, prayerTime: entry.value);
          }
          if (StorageService.getBool('postPrayer', true)) {
            await NotificationService.schedulePostPrayerReminder(id: notificationId++, prayerName: entry.key, prayerTime: entry.value);
          }
        }
      }
    }

    if (StorageService.getBool('duhaReminder', true)) {
      final sunrise = prayerTimes['الشروق']!;
      final dhuhr = prayerTimes['الظهر']!;
      final duhaStart = sunrise.add(const Duration(minutes: 15));
      final duhaEnd = dhuhr.subtract(const Duration(minutes: 15));
      final duhaMidpoint = duhaStart.add(Duration(milliseconds: (duhaEnd.difference(duhaStart).inMilliseconds / 2).round()));
      if (duhaMidpoint.isAfter(DateTime.now())) {
        await NotificationService.scheduleDuhaNotification(duhaTime: duhaMidpoint);
      }
    }

    if (StorageService.getBool('morningAdhkar', true)) {
      final morningTime = prayerTimes['الفجر']!.add(const Duration(minutes: 30));
      if (morningTime.isAfter(DateTime.now())) await NotificationService.scheduleMorningAdhkar(time: morningTime);
    }

    if (StorageService.getBool('eveningAdhkar', true)) {
      final eveningTime = prayerTimes['المغرب']!.subtract(const Duration(minutes: 30));
      if (eveningTime.isAfter(DateTime.now())) await NotificationService.scheduleEveningAdhkar(time: eveningTime);
    }

    if (StorageService.getBool('lastThird', true)) {
      try { await NotificationService.scheduleLastThirdOfNight(fajrTime: prayerTimes['الفجر']!); } catch (_) {}
    }

    if (StorageService.getBool('fridayKahf', true)) {
      try { await NotificationService.scheduleFridayKahf(); } catch (_) {}
    }

    if (StorageService.getBool('hourlyDhikr', true)) {
      try { await NotificationService.scheduleHourlyDhikr(); } catch (_) {}
    }

    final now = DateTime.now();
    await StorageService.setLastScheduledDate('${now.year}-${now.month}-${now.day}');
  }

  static Future<Map<String, dynamic>> getNextPrayer() async {
    final prayerTimes = await getPrayerTimes();
    final now = DateTime.now();

    for (final entry in prayerTimes.entries) {
      if (entry.key == 'الشروق') continue;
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

  static Future<double> getQiblaDirection({double? lat, double? lng}) async {
    double latitude;
    double longitude;

    if (lat != null && lng != null) {
      latitude = lat;
      longitude = lng;
    } else {
      final position = await _getCurrentPosition();
      latitude = position.latitude;
      longitude = position.longitude;
    }

    final coordinates = Coordinates(latitude, longitude);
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

  static Future<Map<String, String?>> resolveLocationName(double lat, double lng) async {
    try {
      await setLocaleIdentifier('ar');
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        return {
          'city': place.locality ?? place.subAdministrativeArea ?? place.administrativeArea,
          'country': place.country,
          'countryCode': place.isoCountryCode,
        };
      }
    } catch (_) {}
    return {'city': null, 'country': null, 'countryCode': null};
  }

  static Future<bool> needsRescheduling() async {
    final lastScheduled = StorageService.lastScheduledDate;
    if (lastScheduled == null) return true;
    final now = DateTime.now();
    final todayKey = '${now.year}-${now.month}-${now.day}';
    return lastScheduled != todayKey;
  }
}
