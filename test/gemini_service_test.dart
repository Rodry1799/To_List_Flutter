import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:to_list/models/task_model.dart';
import 'package:to_list/services/gemini_service.dart';

void main() {
  group('GeminiService Tests', () {
    test('Sends x-goog-api-key header and returns parsed reply', () async {
      late Map<String, String> capturedHeaders;
      late Map<String, dynamic> capturedBody;

      final mockClient = MockClient((request) async {
        capturedHeaders = request.headers;
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': 'أهلاً! إليك خطة يومك المقترحة.'},
                  ],
                },
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = GeminiService(
        client: mockClient,
        apiKey: 'test-key-123',
      );

      final reply = await service.generateReply(
        prompt: 'رتب لي مهامي',
        history: const [
          GeminiChatTurn(role: 'user', text: 'مرحباً'),
          GeminiChatTurn(role: 'model', text: 'أهلاً بك!'),
        ],
        userTasks: [
          Task(
            title: 'مراجعة الاختبارات',
            description: 'تشغيل اختبارات التطبيق',
            icon: Icons.check,
            iconColor: Colors.blue,
            time: '10:00 AM',
          ),
        ],
      );

      expect(reply, 'أهلاً! إليك خطة يومك المقترحة.');
      expect(capturedHeaders['x-goog-api-key'], 'test-key-123');
      expect((capturedBody['contents'] as List).length, 3);
      final sysText =
          capturedBody['systemInstruction']['parts'][0]['text'] as String;
      expect(sysText, contains('مراجعة الاختبارات'));
    });

    test('Falls back to secondary model on 503 transient error', () async {
      int callCount = 0;
      final mockClient = MockClient((request) async {
        callCount++;
        if (callCount == 1) {
          return http.Response('{"error":{"code":503,"message":"Busy"}}', 503);
        }
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': 'رد من النموذج البديل'},
                  ],
                },
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = GeminiService(client: mockClient, apiKey: 'test-key');
      final reply = await service.generateReply(prompt: 'مرحباً');

      expect(callCount, 2);
      expect(reply, 'رد من النموذج البديل');
    });

    test('Throws GeminiException on 401/403 authentication failure', () async {
      final mockClient = MockClient((request) async {
        return http.Response('{"error":{"code":403,"message":"Denied"}}', 403);
      });

      final service = GeminiService(client: mockClient, apiKey: 'bad-key');

      expect(
        () => service.generateReply(prompt: 'اختبار'),
        throwsA(
          isA<GeminiException>().having((e) => e.statusCode, 'statusCode', 403),
        ),
      );
    });

    test('Throws GeminiException on timeout', () async {
      final mockClient = MockClient((request) async {
        throw TimeoutException('Timed out');
      });

      final service = GeminiService(client: mockClient, apiKey: 'test-key');

      expect(
        () => service.generateReply(prompt: 'اختبار المهلة'),
        throwsA(isA<GeminiException>()),
      );
    });

    test('Throws GeminiException when API key is missing', () async {
      final mockClient = MockClient((request) async {
        return http.Response('{}', 200);
      });

      final service = GeminiService(client: mockClient, apiKey: '');

      expect(
        () => service.generateReply(prompt: 'اختبار'),
        throwsA(isA<GeminiException>()),
      );
    });
  });
}
