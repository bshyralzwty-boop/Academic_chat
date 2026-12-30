
import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  static const String apiUrl =
      String.fromEnvironment('AI_API_URL');

  static const String apiKey =
      String.fromEnvironment('AI_API_KEY');

  static Future<String> sendMessage(String message) async {
    final text = message.trim();

    if (text.isEmpty) {
      return 'اكتب رسالتك أولاً يا صديقي ❤️';
    }

    // معالجة العمليات الحسابية البسيطة
    final mathAnswer = _solveMath(text);
    if (mathAnswer != null) {
      return mathAnswer;
    }

    if (apiUrl.isEmpty || apiKey.isEmpty) {
      return 'مرحباً بك في عبودي AI ❤️\n'
          'خدمة الذكاء الاصطناعي تحتاج إلى إعداد الاتصال.';
    }

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini',
          'messages': [
            {
              'role': 'system',
              'content':
                  'أنت عبودي AI، مساعد عربي ذكي وودود. '
                  'تحدث مع المستخدم بأسلوب طبيعي ولطيف. '
                  'أجب عن الأسئلة بدقة، واشرح الرياضيات '
                  'والعلوم بطريقة سهلة ومفهومة. '
                  'استخدم اللغة العربية ما لم يطلب المستخدم غير ذلك.',
            },
            {
              'role': 'user',
              'content': text,
            },
          ],
          'temperature': 0.7,
        }),
      ).timeout(const Duration(seconds: 60));

      if (response.statusCode != 200) {
        return 'تعذر الحصول على إجابة حالياً. '
            'رمز الخطأ: ${response.statusCode}';
      }

      final data = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      final answer =
          data['choices']?[0]?['message']?['content'];

      if (answer is String && answer.trim().isNotEmpty) {
        return answer.trim();
      }

      return 'لم أتمكن من فهم الرد. حاول مرة أخرى.';
    } on FormatException {
      return 'وصل رد غير مفهوم من خدمة الذكاء الاصطناعي.';
    } catch (_) {
      return 'تعذر الاتصال. تحقق من الإنترنت وحاول مجدداً.';
    }
  }

  static String? _solveMath(String input) {
    final match = RegExp(
      r'^\s*(-?\d+(?:\.\d+)?)\s*([+\-*/×÷])\s*(-?\d+(?:\.\d+)?)\s*\??\s*$',
    ).firstMatch(input);

    if (match == null) return null;

    final a = double.parse(match.group(1)!);
    final operator = match.group(2)!;
    final b = double.parse(match.group(3)!);

    double result;

    switch (operator) {
      case '+':
        result = a + b;
        break;
      case '-':
        result = a - b;
        break;
      case '*':
      case '×':
        result = a * b;
        break;
      case '/':
      case '÷':
        if (b == 0) {
          return 'لا يمكن القسمة على صفر.';
        }
        result = a / b;
        break;
      default:
        return null;
    }

    final answer = result == result.roundToDouble()
        ? result.toInt().toString()
        : result.toString();

    return '🧮 الحل:\n$a $operator $b = $answer';
  }
}
