import 'package:hive/hive.dart';
import 'chat_message.dart';

part 'chat_session.g.dart';

@HiveType(typeId: 0)
class ChatSession extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title; // حذف final برای امکان تغییر نام

  @HiveField(2)
  final List<ChatMessage> messages;

  @HiveField(3)
  DateTime timestamp; // حذف final برای به‌روزرسانی زمان

  @HiveField(4)
  bool isPinned; // حذف final برای امکان پین کردن

  ChatSession({
    required this.id,
    required this.title,
    required this.messages,
    required this.timestamp,
    this.isPinned = false,
  });
}