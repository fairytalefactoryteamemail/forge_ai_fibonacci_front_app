import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import 'message_shell.dart';

class SystemBubble extends StatelessWidget {
  final ChatMessage message;
  const SystemBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return MessageShell(
      isUser: false,
      content: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1D23),
          borderRadius: BorderRadius.circular(MessageDims.bubbleRadius),
          border: Border.all(color: const Color(0xFF2A4A7F)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.settings,
              size: 16,
              color: Color(0xFF3B82F6),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                message.content,
                style: const TextStyle(
                  color: Color(0xFFA1A1AA),
                  fontFamily: 'Vazirmatn',
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}