import 'dart:convert';
import 'package:http/http.dart' as http;

class HijriService {
  static int getMethodForCountry(String? countryCode) {
    switch (countryCode?.toUpperCase()) {
      case 'SA':
      case 'BH':
      case 'YE':
      case 'OM':
        return 4;
      case 'EG':
        return 5;
      case 'AE':
        return 8;
      case 'KW':
        return 9;
      case 'QA':
        return 10;
      case 'SG':
      case 'MY':
      case 'ID':
        return 11;
      case 'TR':
        return 13;
      case 'US':
      case 'CA':
        return 2;
      case 'PK':
      case 'IN':
      case 'BD':
        return 1;
      default:
        return 3;
    }
  }

  static Future<Map<String, dynamic>?> fetchHijriDate({
    required double lat,
    required double lng,
    String? countryCode,
  }) async {
    try {
      final now = DateTime.now();
      final date =
          '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}';
      final method = getMethodForCountry(countryCode);

      final uri = Uri.parse(
        'https://api.aladhan.com/v1/timings/$date?latitude=$lat&longitude=$lng&method=$method',
      );

      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body);
      if (data['code'] == 200 && data['data']?['date']?['hijri'] != null) {
        final hijri = data['data']['date']['hijri'];
        return {
          'day': hijri['day'],
          'month': hijri['month']['ar'],
          'monthNumber': hijri['month']['number'],
          'year': hijri['year'],
          'weekday': hijri['weekday']['ar'],
        };
      }
    } catch (_) {}
    return _calculateHijriLocal();
  }

  static const List<String> hijriMonths = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static Map<String, dynamic> _calculateHijriLocal() {
    final today = DateTime.now();
    final gYear = today.year;
    final gMonth = today.month;
    final gDay = today.day;

    final jd =
        ((1461 * (gYear + 4800 + ((gMonth - 14) ~/ 12))) ~/ 4) +
        ((367 * (gMonth - 2 - 12 * ((gMonth - 14) ~/ 12))) ~/ 12) -
        ((3 * ((gYear + 4900 + ((gMonth - 14) ~/ 12)) ~/ 100)) ~/ 4) +
        gDay -
        32075;

    final l = jd - 1948440 + 10632;
    final n = (l - 1) ~/ 10631;
    final l2 = l - 10631 * n + 354;
    final j = ((10985 - l2) ~/ 5316) * ((50 * l2) ~/ 17719) +
        (l2 ~/ 5670) * ((43 * l2) ~/ 15238);
    final l3 = l2 -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;
    final month = (24 * l3) ~/ 709;
    final day = l3 - (709 * month) ~/ 24;
    final year = 30 * n + j - 30;

    return {
      'day': day.toString(),
      'month': hijriMonths[month - 1],
      'monthNumber': month,
      'year': year.toString(),
      'weekday': '',
    };
  }
}
