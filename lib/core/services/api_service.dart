import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:mitra/features/chat/data/models/selected_model.dart';

class LLMService {
  // Send message to the selected model using our backend API
  static Future<String> sendMessage(String userMessage, String model) async {
    // We try to use the selected API URL from the UI (which updates correctly on logo press)
    String apiUrl = SelectedModel.url;

    // Fallback if somehow it's empty
    if (apiUrl.isEmpty) {
      if (model.toLowerCase().contains('nemotron')) {
        apiUrl = "https://chat-api-g1zt.onrender.com/nemotron";
      } else if (model.toLowerCase().contains('glm')) {
        apiUrl = "https://chat-api-g1zt.onrender.com/glmair";
      } else if (model.toLowerCase() == 'llama') {
        apiUrl = "https://chat-api-g1zt.onrender.com/llama";
      } else {
        apiUrl = "https://chat-api-g1zt.onrender.com/chatgpt";
      }
    }

    final url = Uri.parse(apiUrl);

    final requestBody = {
      'message': userMessage,
      'history': [] // Chat context is already built in the main full prompt in flutter, so empty here
    };

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['reply'] != null) {
          return data['reply'].toString();
        } else {
          return "Unexpected response format from server.";
        }
      } else {
        debugPrint('❌ Server Failed: ${response.statusCode} - ${response.body}');
        return 'Server error ${response.statusCode} 😓';
      }
    } catch (e) {
      debugPrint('❌ Server Error: $e');
      return 'Connection error with the server 😓';
    }
  }
}

// Keep old class name for backward compatibility
class GeminiService {
  static Future<String> sendMessage(String userMessage) async {
    return LLMService.sendMessage(userMessage, 'gemini');
  }
}
