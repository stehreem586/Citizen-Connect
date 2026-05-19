import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_message.dart';
import 'package:uuid/uuid.dart';

final chatServiceProvider = Provider((ref) => ChatService());

class ChatService {
  final _uuid = const Uuid();

  Future<ChatMessage> sendMessage(String text) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    String responseText = _generateResponse(text);

    return ChatMessage(
      id: _uuid.v4(),
      text: responseText,
      isUser: false,
      timestamp: DateTime.now(),
    );
  }

  String _generateResponse(String input) {
    final lowerInput = input.toLowerCase();

    if (lowerInput.contains('hello') || lowerInput.contains('hi')) {
      return "Hello! How can I help you today?";
    } else if (lowerInput.contains('complaint') || lowerInput.contains('file')) {
      return "To file a complaint, tap the '+' button on the dashboard.";
    } else if (lowerInput.contains('status')) {
      return "You can check the status of your complaints in the 'My Complaints' section.";
    } else if (lowerInput.contains('department')) {
      return "We have various departments like Water, Electricity, and Sanitation to handle your specific issues.";
    } else if (lowerInput.contains('contact') || lowerInput.contains('help')) {
      return "You can contact our support team at support@example.com for further assistance.";
    } else {
      return "I'm not sure I understand. Can you try asking about filing a complaint or checking status?";
    }
  }
}
