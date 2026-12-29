
import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static const String apiUrl = String.fromEnvironment('AI_API_URL');
  static const String apiKey = String.fromEnvironment('AI_API_KEY');

  static Future<String> sendMessage(String message) async {
    if (apiUrl.isEmpty || apiKey.isEmpty) {
      return 'مرحباً بك! ❤️ محرك الذكاء الاصطناعي يحتاج إلى إعداد الاتصال أولاً.';
    }

    try {
      final response = await http
          .post(
            Uri.parse(apiUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode({
              'model': 'YOUR_MODEL_NAME',
              'messages': [
                {
                  'role': 'system',
                  'content':
                      'أنت عبودي AI، مساعد عربي ذكي ولطيف. أجب بوضوح واهتمام.',
                },
                {
                  'role': 'user',
                  'content': message,
                },
              ],
            }),
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode != 200) {
        return 'تعذر الحصول على إجابة حالياً. حاول مرة أخرى.';
      }

      final data = jsonDecode(response.body);

      final answer = data['choices']?[0]?['message']?['content'];

      if (answer is String && answer.trim().isNotEmpty) {
        return answer.trim();
      }

      return 'لم أتمكن من فهم الرد. حاول مرة أخرى.';
    } catch (_) {
      return 'تعذر الاتصال بخدمة الذكاء الاصطناعي. تحقق من الإنترنت.';
    }
  }
}
