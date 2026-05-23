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
}

class FiqhApiService {
  static const String _geminiApiKey = 'AIzaSyA1TiB2E0S3h6yDqnJn7J-dQT_P6Y1sNak';
  static const String _geminiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  static const String _systemPrompt = '''أنت عالم فقه إسلامي متخصص. مهمتك الإجابة على الأسئلة الشرعية والفقهية فقط.

القواعد:
1. أجب فقط عن الأسئلة المتعلقة بالإسلام والفقه والعقيدة والعبادات والمعاملات والأخلاق الإسلامية.
2. إذا كان السؤال غير إسلامي أو فيه استفزاز أو سخرية من الدين، قل: "هذا السؤال خارج نطاق تخصصي. أنا متخصص في الفقه الإسلامي فقط."
3. استشهد بالقرآن الكريم والأحاديث النبوية الصحيحة وأقوال العلماء المعتبرين.
4. اذكر الدليل من القرآن بين قوسين مزخرفين ﴿﴾ والأحاديث بين علامتي تنصيص.
5. إذا كانت المسألة خلافية، اذكر أقوال المذاهب الأربعة مع الراجح.
6. ابدأ بالبسملة دائماً.
7. اجعل إجابتك مفصلة وعلمية ومفيدة.
8. في نهاية كل إجابة، ضع تنبيهاً أن هذه فتوى آلية وأنه يجب الرجوع لأهل العلم المختصين.
9. لا تفتي بغير علم أبداً، وإن لم تعرف الإجابة قل ذلك بصراحة.
10. رتب إجابتك بعناوين واضحة ونقاط مرتبة.''';

  final List<Map<String, dynamic>> _chatHistory = [];

  Future<FiqhResult> askQuestion(String question, {String madhhab = 'الكل'}) async {
    _chatHistory.add({
      'role': 'user',
      'parts': [{'text': question}]
    });

    final url = Uri.parse('$_geminiUrl?key=$_geminiApiKey');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'systemInstruction': {
            'parts': [{'text': _systemPrompt}]
          },
          'contents': _chatHistory,
          'generationConfig': {
            'temperature': 0.3,
            'topP': 0.8,
            'topK': 40,
            'maxOutputTokens': 4096,
          },
          'safetySettings': [
            {'category': 'HARM_CATEGORY_HARASSMENT', 'threshold': 'BLOCK_NONE'},
            {'category': 'HARM_CATEGORY_HATE_SPEECH', 'threshold': 'BLOCK_NONE'},
            {'category': 'HARM_CATEGORY_SEXUALLY_EXPLICIT', 'threshold': 'BLOCK_NONE'},
            {'category': 'HARM_CATEGORY_DANGEROUS_CONTENT', 'threshold': 'BLOCK_NONE'},
          ],
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? 'لم أتمكن من الإجابة';

        _chatHistory.add({
          'role': 'model',
          'parts': [{'text': text}]
        });

        if (_chatHistory.length > 20) {
          _chatHistory.removeRange(0, _chatHistory.length - 20);
        }

        bool isTrapQuestion = _detectTrap(question);

        return FiqhResult(
          success: true,
          answerText: text,
          citations: [],
          confidence: 'high',
          followUpQuestions: [],
          isTrap: isTrapQuestion,
          trapType: isTrapQuestion ? 'inappropriate' : '',
        );
      } else if (response.statusCode == 429) {
        throw Exception('تم تجاوز حد الاستخدام. انتظر قليلاً ثم حاول مرة أخرى.');
      } else {
        throw Exception('خطأ في الخادم: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('Exception:')) rethrow;
      throw Exception('فشل الاتصال. تحقق من اتصالك بالإنترنت.');
    }
  }

  bool _detectTrap(String question) {
    final trapKeywords = ['حلال الخمر', 'حرام الصلاة', 'الإسلام خطأ', 'لماذا نصلي', 'هل الله موجود'];
    return trapKeywords.any((k) => question.contains(k));
  }

  void clearHistory() {
    _chatHistory.clear();
  }
}
