import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FibonacciApiService {
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 300),
  ));

  Future<String?> _getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('api_key');
  }

  Future<String> sendChatStream(
    List<Map<String, String>> messages, {
    required String model,
    required Function(String chunk) onChunk,
    String? conversationId,
  }) async {
    final apiKey = await _getApiKey();
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw Exception('توکن API تنظیم نشده است. لطفاً به تنظیمات بروید.');
    }

    // ✅ ساختار دقیقاً مثل کد Python نمونه
    final requestBody = {
      'model': model,
      'messages': messages,
      'temperature': 0.6,
      'max_tokens': 4096,
    };

   
      print('📤 Request:');
      print('   Model: $model');
      print('   Messages: ${messages.length}');
      print('   Body: ${jsonEncode(requestBody)}');
    

    try {
      // ✅ درخواست ساده JSON (بدون stream)
      final response = await _dio.post(
        'https://my.fibonacci.monster/api/v1/chat/completions',
        data: requestBody,
        options: Options(
          headers: {
            'Authorization': 'Bearer ${apiKey.trim()}',
            'Content-Type': 'application/json',
          },
          responseType: ResponseType.json,
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('کد ${response.statusCode}\n${response.data}');
      }

      // ✅ استخراج محتوا
      final data = response.data as Map;
      final choices = data['choices'] as List;
      final message = choices[0]['message'] as Map;
      final content = message['content'] as String;

      if (kDebugMode) {
        print('✅ Response: ${content.length} chars');
      }

      // ✅ شبیه‌سازی typing effect
      await _simulateTyping(content, onChunk);

      return content;

    } on DioException catch (e) {
      String error = 'خطای شبکه';
      if (e.response != null) {
        error += ' (کد: ${e.response?.statusCode})';
        final body = e.response?.data;
        if (body != null) {
          error += '\n\n$body';
        }
      }
      throw Exception(error);
    } catch (e) {
      throw Exception('خطا: $e');
    }
  }

  /// شبیه‌سازی typing effect
  Future<void> _simulateTyping(String content, Function(String chunk) onChunk) async {
    const maxDurationMs = 3000;
    final numChunks = (content.length / 4).ceil();
    if (numChunks == 0) return;
    
    final delayMs = (maxDurationMs / numChunks).clamp(1, 25).toInt();

    for (int i = 0; i < content.length; i += 4) {
      final end = (i + 4 < content.length) ? i + 4 : content.length;
      onChunk(content.substring(i, end));
      if (delayMs > 0) {
        await Future.delayed(Duration(milliseconds: delayMs));
      }
    }
  }
}