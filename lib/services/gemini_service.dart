import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:to_list/config/gemini_config.dart';
import 'package:to_list/models/task_model.dart';

class GeminiChatTurn {
  final String role; // 'user' or 'model'
  final String text;

  const GeminiChatTurn({required this.role, required this.text});

  Map<String, dynamic> toContentMap() => {
    'role': role,
    'parts': [
      {'text': text},
    ],
  };
}

class GeminiException implements Exception {
  final String message;
  final int? statusCode;

  const GeminiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class GeminiService {
  static GeminiService? _instance;
  final http.Client _client;
  final String? _overrideApiKey;

  GeminiService({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _overrideApiKey = apiKey;

  static GeminiService get instance {
    _instance ??= GeminiService();
    return _instance!;
  }

  String get _apiKey {
    final override = _overrideApiKey?.trim();
    if (override != null && override.isNotEmpty) return override;
    return GeminiConfig.apiKey;
  }

  /// إرسال رسالة والحصول على رد من Gemini مع دعم السياق وتعدد الأدوار
  Future<String> generateReply({
    required String prompt,
    List<GeminiChatTurn> history = const [],
    List<Task> userTasks = const [],
    String? systemInstruction,
  }) async {
    final trimmedPrompt = prompt.trim();
    if (trimmedPrompt.isEmpty) {
      throw const GeminiException('يرجى كتابة رسالة صالحة.');
    }

    final key = _apiKey;
    if (key.isEmpty) {
      throw const GeminiException(
        'مفتاح Gemini API غير مهيأ. تأكد من وجود GEMINI_API_KEY في ملف .env.',
      );
    }

    final resolvedSystemInstruction =
        systemInstruction ?? _buildDefaultSystemInstruction(userTasks);

    final contents = <Map<String, dynamic>>[
      ...history.map((turn) => turn.toContentMap()),
      GeminiChatTurn(role: 'user', text: trimmedPrompt).toContentMap(),
    ];

    final payload = <String, dynamic>{
      'systemInstruction': {
        'parts': [
          {'text': resolvedSystemInstruction},
        ],
      },
      'contents': contents,
      'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 1024},
    };

    final modelsToTry = _buildModelOrder();
    GeminiException? lastRetryableError;

    for (final model in modelsToTry) {
      try {
        final uri = Uri.parse(
          '${GeminiConfig.baseUrl}/models/$model:generateContent',
        );

        final response = await _client
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': key,
              },
              body: jsonEncode(payload),
            )
            .timeout(GeminiConfig.requestTimeout);

        if (response.statusCode == 200) {
          return _extractTextFromResponse(response.body);
        }

        final status = response.statusCode;
        // أخطاء ضغط الخادم المؤقتة (503/429) -> نجرب النموذج البديل تلقائياً
        if (status == 503 || status == 429) {
          lastRetryableError = GeminiException(
            status == 429
                ? 'تم تجاوز حد الطلبات مؤقتاً، يرجى المحاولة بعد لحظات.'
                : 'نموذج الذكاء الاصطناعي مزدحم حالياً، يرجى المحاولة بعد قليل.',
            statusCode: status,
          );
          debugPrint('Gemini model $model returned transient status $status');
          continue;
        }

        if (status == 401 || status == 403) {
          throw GeminiException(
            'فشل التحقق من صلاحية مفتاح Gemini API (رمز $status).',
            statusCode: status,
          );
        }

        if (status == 404) {
          lastRetryableError = GeminiException(
            'النموذج المطلوب غير متاح حالياً ($model).',
            statusCode: status,
          );
          continue;
        }

        throw GeminiException(
          _extractSafeApiError(response.body, status),
          statusCode: status,
        );
      } on TimeoutException {
        throw const GeminiException(
          'انتهت مهلة الاتصال بخدمة الذكاء الاصطناعي. تحقق من سرعة الإنترنت وحاول مجدداً.',
        );
      } on SocketException {
        throw const GeminiException(
          'تعذر الاتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.',
        );
      } on http.ClientException {
        throw const GeminiException(
          'حدث خطأ في اتصال الشبكة أثناء التواصل مع خدمة الذكاء الاصطناعي.',
        );
      } on FormatException {
        throw const GeminiException(
          'تم استلام استجابة غير صالحة من الخادم.',
        );
      } on GeminiException {
        rethrow;
      } catch (e) {
        debugPrint('Gemini unexpected error: ${e.runtimeType}');
        throw const GeminiException(
          'حدث خطأ غير متوقع أثناء معالجة الطلب.',
        );
      }
    }

    throw lastRetryableError ??
        const GeminiException('تعذر الحصول على استجابة من خدمة Gemini حالياً.');
  }

  List<String> _buildModelOrder() {
    final preferred = GeminiConfig.modelName;
    final list = <String>[preferred];
    for (final fallback in GeminiConfig.fallbackModels) {
      if (!list.contains(fallback)) {
        list.add(fallback);
      }
    }
    return list;
  }

  String _extractTextFromResponse(String body) {
    final decoded = jsonDecode(body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw const GeminiException('لم يُرجع المساعد أي رد، حاول إعادة صياغة سؤالك.');
    }

    final firstCandidate = candidates.first as Map<String, dynamic>;
    final content = firstCandidate['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;

    if (parts == null || parts.isEmpty) {
      throw const GeminiException('الرد المستلم فارغ، يرجى المحاولة مرة أخرى.');
    }

    final buffer = StringBuffer();
    for (final part in parts) {
      if (part is Map<String, dynamic> && part['text'] is String) {
        buffer.write(part['text'] as String);
      }
    }

    final result = buffer.toString().trim();
    if (result.isEmpty) {
      throw const GeminiException('الرد المستلم فارغ، يرجى المحاولة مرة أخرى.');
    }
    return result;
  }

  String _extractSafeApiError(String body, int status) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> &&
          decoded['error'] is Map<String, dynamic>) {
        final msg = decoded['error']['message']?.toString();
        if (msg != null && msg.isNotEmpty) {
          return 'خطأ من خدمة Gemini ($status): $msg';
        }
      }
    } catch (_) {}
    return 'تعذر إتمام الطلب (رمز الحالة: $status).';
  }

  String _buildDefaultSystemInstruction(List<Task> userTasks) {
    final basePrompt = '''
أنت المساعد الذكي لتطبيق إدارة المهام "To-List" (Adventure Creed).
مهمتك مساعدة المستخدم باللغة العربية (أو بلغة سؤاله) في:
1. تنظيم يومه وترتيب أولوياته وتقديم نصائح إنتاجية عملية.
2. تفكيك المهام الكبيرة إلى خطوات صغيرة قابلة للتنفيذ.
3. الإجابة عن أسئلة استخدام التطبيق (إضافة المهام، التقويم المدمج بالرئيسية، مؤقت بومودورو للتركيز، الدردشة ومشاركة المهام، تتبع التقدم، وتغيير الألوان والثيم).
اجعل إجاباتك واضحة، مختصرة، ومفيدة، واستخدم نقاطاً منظمة عند الحاجة.
''';

    if (userTasks.isEmpty) {
      return '$basePrompt\nحالة مهام المستخدم الحالية: لا توجد مهام مسجلة حالياً.';
    }

    final pending = userTasks.where((t) => !t.isCompleted).toList();
    final completed = userTasks.where((t) => t.isCompleted).length;
    final sampleTasks = pending
        .take(10)
        .map(
          (t) => '- ${t.title} (الوقت: ${t.time}، التقدم: ${t.effectiveProgress.toInt()}%)',
        )
        .join('\n');

    return '''
$basePrompt
ملخص مهام المستخدم الحالية:
- إجمالي المهام: ${userTasks.length} (مكتملة: $completed، معلقة: ${pending.length})
أبرز المهام المعلقة:
${sampleTasks.isEmpty ? 'لا توجد مهام معلقة حالياً.' : sampleTasks}
''';
  }
}
