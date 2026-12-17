import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import 'user_bubble.dart';
import 'ai_bubble.dart';
import 'system_bubble.dart';

class MessageRow extends StatelessWidget {
  final ChatMessage message;

  const MessageRow({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    switch (message.role) {
      case 'user':
        return UserBubble(
          key: ValueKey(message.effectiveId),
          message: message,
        );
      case 'system':
        return SystemBubble(
          key: ValueKey(message.effectiveId),
          message: message,
        );
      default:
        return AiBubble(
          key: ValueKey(message.effectiveId),
          message: message,
        );
    }
  }
}