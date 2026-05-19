import 'package:flutter/material.dart';
import '../screens/chat_screen.dart';

class ChatbotFAB extends StatelessWidget {
  final String? heroTag;
  const ChatbotFAB({super.key, this.heroTag});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: heroTag ?? 'chatbot_fab',
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ChatScreen()),
        );
      },
      backgroundColor: Theme.of(context).primaryColor,
      tooltip: 'Chat Assistant',
      child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
    );
  }
}
