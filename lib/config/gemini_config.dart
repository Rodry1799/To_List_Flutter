import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiConfig {
  static const String baseUrl =
      'https://generativelanguage.googleapis.com/v1beta';

  static const String defaultModel = 'gemini-3.8-flash';

  static const List<String> fallbackModels = [
    'gemini-3.8-flash',
    'gemini-3.1-flash-lite',
    'gemini-flash-latest',
  ];

  static const Duration requestTimeout = Duration(seconds: 25);

  /// قراءة المفتاح من --dart-define أولاً ثم من .env دون طباعته أبداً
  static String get apiKey {
    const envDefine = String.fromEnvironment('GEMINI_API_KEY');
    if (envDefine.trim().isNotEmpty) {
      return envDefine.trim();
    }
    if (dotenv.isInitialized) {
      return (dotenv.env['GEMINI_API_KEY'] ?? '').trim();
    }
    return '';
  }

  /// اسم النموذج المفضل
  static String get modelName {
    const modelDefine = String.fromEnvironment('GEMINI_MODEL');
    if (modelDefine.trim().isNotEmpty) {
      return modelDefine.trim();
    }
    if (dotenv.isInitialized) {
      final envModel = (dotenv.env['GEMINI_MODEL'] ?? '').trim();
      if (envModel.isNotEmpty) return envModel;
    }
    return defaultModel;
  }

  static bool get isConfigured => apiKey.isNotEmpty;
}
