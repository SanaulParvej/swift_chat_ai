import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GroqApiService {
  static String get _baseUrl => dotenv.env['GROQ_BASE_URL'] ?? 'https://api.groq.com/openai/v1/chat/completions';
  static String get _apiKey => dotenv.env['GROQ_API_KEY'] ?? '';
  static String get _model => dotenv.env['GROQ_MODEL'] ?? 'llama-3.1-8b-instant';

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $_apiKey',
  };

  static Future<String> sendMessage(
    String userMessage, {
    List<Map<String, String>>? conversationHistory,
  }) async {
    try {
      List<Map<String, String>> messages = [];

      messages.add({
        'role': 'system',
        'content':
            'You are SwiftChat AI, a helpful and friendly AI assistant. '
            'Provide clear, concise, and accurate responses. Be conversational '
            'and engaging while maintaining professionalism.',
      });

      if (conversationHistory != null && conversationHistory.isNotEmpty) {
        messages.addAll(conversationHistory);
      }

      messages.add({'role': 'user', 'content': userMessage});

      final Map<String, dynamic> requestBody = {
        'model': _model,
        'messages': messages,
        'max_tokens': 1000,
        'temperature': 0.7,
        'top_p': 1,
        'stream': false,
      };

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: _headers,
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);

        final choices = responseData['choices'] as List?;
        if (choices != null && choices.isNotEmpty) {
          final message = choices[0]['message'];
          final content = message['content'] as String?;

          if (content != null && content.isNotEmpty) {
            return content.trim();
          } else {
            throw GroqApiException('Empty response from AI');
          }
        } else {
          throw GroqApiException('No response choices available');
        }
      } else {
        final errorData = json.decode(response.body);
        final errorMessage = errorData['error']?['message'] ?? 'Unknown error';
        throw GroqApiException(
          'API Error (${response.statusCode}): $errorMessage',
        );
      }
    } on SocketException {
      throw GroqApiException(
        'Network error: Please check your internet connection',
      );
    } on FormatException {
      throw GroqApiException('Invalid response format from server');
    } on GroqApiException {
      rethrow;
    } catch (e) {
      throw GroqApiException('Unexpected error: ${e.toString()}');
    }
  }

  static List<Map<String, String>> formatConversationHistory(
    List<dynamic> messages,
  ) {
    List<Map<String, String>> history = [];

    for (var message in messages) {
      if (message.content.trim().isNotEmpty && !message.isTyping) {
        history.add({
          'role': message.type.toString().split('.').last == 'user'
              ? 'user'
              : 'assistant',
          'content': message.content,
        });
      }
    }

    return history;
  }

  static Future<bool> testConnection() async {
    try {
      await sendMessage('Hello');
      return true;
    } catch (e) {
      return false;
    }
  }
}

class GroqApiException implements Exception {
  final String message;

  const GroqApiException(this.message);

  @override
  String toString() => 'GroqApiException: $message';
}