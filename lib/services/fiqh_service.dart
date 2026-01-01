import 'dart:convert';
import 'package:http/http.dart' as http;
class FiqhResult {
  final bool success;
  final String answerText;
  final List<String> citations;
  final String confidence;
  final List<String> followUpQuestions;
  final bool isTrap;
  final String trapType;
  FiqhResult({
    required this.success,
    required this.answerText,
    required this.citations,
    required this.confidence,
    required this.followUpQuestions,
    this.isTrap = false,
    this.trapType = '',
  });
  factory FiqhResult.fromJson(Map<String, dynamic> json) {
    List<String> cites = [];
    if (json['citations'] != null) {
      for (var c in json['citations']) {
        cites.add("${c['text']} (${c['reference']})");
      }
    }
    bool trap = false;
    String tType = '';
    if (json['meta'] != null) {
      trap = json['meta']['trap_detected'] ?? false;
      tType = json['meta']['trap_type'] ?? '';
    }
    return FiqhResult(
      success: json['success'] ?? false,
      answerText: json['answer_text'] ?? "عذراً، لم أتمكن من الإجابة",
      citations: cites,
      confidence: json['confidence'] ?? "low",
      followUpQuestions: (json['follow_up_questions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      isTrap: trap,
      trapType: tType,
    );
  }
}
class FiqhApiService {
  static const String _baseUrl = 'https://fiqh-ai.onrender.com';
  Future<FiqhResult> askQuestion(String question,
      {String madhhab = 'الكل'}) async {
    final url = Uri.parse('$_baseUrl/ask');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'question': question,
          'madhhab': madhhab,
        }),
      );
      if (response.statusCode == 200) {
        final decodedBody = utf8.decode(response.bodyBytes);
        final jsonResponse = jsonDecode(decodedBody);
        return FiqhResult.fromJson(jsonResponse);
      } else if (response.statusCode == 429) {
        throw Exception('تجاوزت حد الاستخدام المسموح. يرجى الانتظار قليلاً.');
      } else if (response.statusCode == 503) {
        throw Exception(
            'الخدمة قيد التجهيز (Building Index)... يرجى المحاولة بعد دقيقة.');
      } else {
        throw Exception('خطأ في الخادم: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('فشل الاتصال: $e');
    }
  }
  Future<bool> checkHealth() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/health'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}