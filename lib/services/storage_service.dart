import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static void init(SharedPreferences prefs) { _prefs = prefs; }
  static SharedPreferences get instance => _prefs;

  static bool get hasSeenOnboarding => _prefs.getBool('hasSeenOnboarding') ?? false;
  static Future<void> setOnboardingSeen() => _prefs.setBool('hasSeenOnboarding', true);

  static String get calculationMethod => _prefs.getString('calculationMethod') ?? 'auto';
  static Future<void> setCalculationMethod(String method) => _prefs.setString('calculationMethod', method);
  static String get madhab => _prefs.getString('madhab') ?? 'shafi';
  static Future<void> setMadhab(String madhab) => _prefs.setString('madhab', madhab);

  static bool get notificationsEnabled => _prefs.getBool('notificationsEnabled') ?? true;
  static Future<void> setNotificationsEnabled(bool enabled) => _prefs.setBool('notificationsEnabled', enabled);
  static bool get adhanEnabled => _prefs.getBool('adhanEnabled') ?? true;
  static Future<void> setAdhanEnabled(bool enabled) => _prefs.setBool('adhanEnabled', enabled);
  static String get selectedMuezzin => _prefs.getString('selectedMuezzin') ?? 'default';
  static Future<void> setSelectedMuezzin(String muezzin) => _prefs.setString('selectedMuezzin', muezzin);

  static bool getBool(String key, [bool defaultValue = false]) => _prefs.getBool(key) ?? defaultValue;
  static Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  static String? getString(String key) => _prefs.getString(key);
  static Future<void> setString(String key, String value) => _prefs.setString(key, value);

  static double? get savedLatitude => _prefs.getDouble('latitude');
  static double? get savedLongitude => _prefs.getDouble('longitude');
  static String? get savedCity => _prefs.getString('city');
  static String? get savedCountry => _prefs.getString('country');
  static String? get savedCountryCode => _prefs.getString('countryCode');

  static Future<void> saveLocation({required double lat, required double lng, String? city, String? country, String? countryCode}) async {
    await _prefs.setDouble('latitude', lat);
    await _prefs.setDouble('longitude', lng);
    if (city != null) await _prefs.setString('city', city);
    if (country != null) await _prefs.setString('country', country);
    if (countryCode != null) await _prefs.setString('countryCode', countryCode);
  }

  static String? get lastScheduledDate => _prefs.getString('lastScheduledDate');
  static Future<void> setLastScheduledDate(String date) => _prefs.setString('lastScheduledDate', date);

  static int get lastReadSurah => _prefs.getInt('lastReadSurah') ?? 1;
  static Future<void> setLastReadSurah(int surah) => _prefs.setInt('lastReadSurah', surah);
  static int get lastReadAyah => _prefs.getInt('lastReadAyah') ?? 1;
  static Future<void> setLastReadAyah(int ayah) => _prefs.setInt('lastReadAyah', ayah);

  static List<String> get favoriteSurahs => _prefs.getStringList('favoriteSurahs') ?? [];
  static Future<void> toggleFavoriteSurah(String surahNumber) async {
    final list = favoriteSurahs;
    if (list.contains(surahNumber)) { list.remove(surahNumber); } else { list.add(surahNumber); }
    await _prefs.setStringList('favoriteSurahs', list);
  }
  static bool isSurahFavorite(String surahNumber) => favoriteSurahs.contains(surahNumber);

  static List<String> get playedPrayersToday {
    final today = DateTime.now();
    final key = 'played_${today.year}_${today.month}_${today.day}';
    return _prefs.getStringList(key) ?? [];
  }
  static Future<void> markPrayerPlayed(String prayerName) async {
    final today = DateTime.now();
    final key = 'played_${today.year}_${today.month}_${today.day}';
    final list = _prefs.getStringList(key) ?? [];
    if (!list.contains(prayerName)) { list.add(prayerName); await _prefs.setStringList(key, list); }
  }

  static int get prayerStreak {
    int streak = 0;
    var date = DateTime.now();
    while (true) {
      final key = 'played_${date.year}_${date.month}_${date.day}';
      final prayers = _prefs.getStringList(key) ?? [];
      if (prayers.length >= 5) { streak++; date = date.subtract(const Duration(days: 1)); } else { break; }
    }
    return streak;
  }

  static int get dailyAdhkarCount => _prefs.getInt('dailyAdhkarCount_$_todayKey') ?? 0;
  static Future<void> incrementAdhkarCount() async {
    final count = dailyAdhkarCount + 1;
    await _prefs.setInt('dailyAdhkarCount_$_todayKey', count);
  }

  static int get totalAdhkarCount => _prefs.getInt('totalAdhkarCount') ?? 0;
  static Future<void> incrementTotalAdhkar() async {
    await _prefs.setInt('totalAdhkarCount', totalAdhkarCount + 1);
  }

  static int get totalQuranPages => _prefs.getInt('totalQuranPages') ?? 0;
  static Future<void> incrementQuranPages() async {
    await _prefs.setInt('totalQuranPages', totalQuranPages + 1);
  }

  static int get launchCount => _prefs.getInt('launchCount') ?? 0;
  static Future<void> incrementLaunchCount() async {
    await _prefs.setInt('launchCount', launchCount + 1);
  }
  static bool get hasRated => _prefs.getBool('hasRated') ?? false;
  static Future<void> setHasRated() => _prefs.setBool('hasRated', true);

  static String get _todayKey {
    final now = DateTime.now();
    return '${now.year}_${now.month}_${now.day}';
  }
}
