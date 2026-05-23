import 'package:flutter/material.dart';
import '../../services/storage_service.dart';
import '../../services/prayer_service.dart';
import '../../services/hijri_service.dart';

class AppProvider extends ChangeNotifier {
  Map<String, DateTime>? _prayerTimes;
  Map<String, dynamic>? _hijriDate;
  String? _city;
  String? _country;
  String? _countryCode;
  double? _latitude;
  double? _longitude;
  bool _isLoadingPrayers = false;
  bool _isLoadingHijri = false;
  String? _prayerError;
  ThemeMode _themeMode = ThemeMode.dark;

  Map<String, DateTime>? get prayerTimes => _prayerTimes;
  Map<String, dynamic>? get hijriDate => _hijriDate;
  String? get city => _city;
  String? get country => _country;
  String? get countryCode => _countryCode;
  double? get latitude => _latitude;
  double? get longitude => _longitude;
  bool get isLoadingPrayers => _isLoadingPrayers;
  bool get isLoadingHijri => _isLoadingHijri;
  String? get prayerError => _prayerError;
  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  AppProvider() {
    _loadTheme();
  }

  void _loadTheme() {
    final saved = StorageService.getString('themeMode');
    if (saved == 'light') {
      _themeMode = ThemeMode.light;
    } else {
      _themeMode = ThemeMode.dark;
    }
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    StorageService.setString('themeMode', _themeMode == ThemeMode.dark ? 'dark' : 'light');
    notifyListeners();
  }

  void setTheme(ThemeMode mode) {
    _themeMode = mode;
    StorageService.setString('themeMode', mode == ThemeMode.dark ? 'dark' : 'light');
    notifyListeners();
  }

  String get locationLabel {
    final parts = [_city, _country].where((e) => e != null && e.isNotEmpty).toList();
    if (parts.isNotEmpty) return parts.join('، ');
    if (_latitude != null && _longitude != null) {
      return '${_latitude!.toStringAsFixed(3)}, ${_longitude!.toStringAsFixed(3)}';
    }
    return 'جاري تحديد الموقع...';
  }

  Map<String, dynamic>? get nextPrayer {
    if (_prayerTimes == null) return null;
    final now = DateTime.now();
    for (final entry in _prayerTimes!.entries) {
      if (entry.key == 'الشروق') continue;
      if (entry.value.isAfter(now)) {
        return {
          'name': entry.key,
          'time': entry.value,
          'remaining': entry.value.difference(now),
        };
      }
    }
    if (_prayerTimes!['الفجر'] != null) {
      final tomorrowFajr = _prayerTimes!['الفجر']!.add(const Duration(days: 1));
      return {
        'name': 'الفجر',
        'time': tomorrowFajr,
        'remaining': tomorrowFajr.difference(now),
      };
    }
    return null;
  }

  Future<void> loadSavedLocation() async {
    _latitude = StorageService.savedLatitude;
    _longitude = StorageService.savedLongitude;
    _city = StorageService.savedCity;
    _country = StorageService.savedCountry;
    _countryCode = StorageService.savedCountryCode;
    if (_latitude != null && _longitude != null) {
      notifyListeners();
      await loadPrayerTimes();
      await loadHijriDate();
    }
  }

  Future<void> updateLocation({required double lat, required double lng}) async {
    _latitude = lat;
    _longitude = lng;
    final locationInfo = await PrayerService.resolveLocationName(lat, lng);
    _city = locationInfo['city'];
    _country = locationInfo['country'];
    _countryCode = locationInfo['countryCode'];
    await StorageService.saveLocation(lat: lat, lng: lng, city: _city, country: _country, countryCode: _countryCode);
    notifyListeners();
    await loadPrayerTimes();
    await loadHijriDate();
  }

  Future<void> loadPrayerTimes() async {
    if (_latitude == null || _longitude == null) return;
    _isLoadingPrayers = true;
    _prayerError = null;
    notifyListeners();
    try {
      _prayerTimes = await PrayerService.getPrayerTimes(lat: _latitude!, lng: _longitude!);
      _prayerError = null;
    } catch (e) {
      _prayerError = e.toString();
    }
    _isLoadingPrayers = false;
    notifyListeners();
  }

  Future<void> loadHijriDate() async {
    if (_latitude == null || _longitude == null) return;
    _isLoadingHijri = true;
    notifyListeners();
    _hijriDate = await HijriService.fetchHijriDate(lat: _latitude!, lng: _longitude!, countryCode: _countryCode);
    _isLoadingHijri = false;
    notifyListeners();
  }
}
