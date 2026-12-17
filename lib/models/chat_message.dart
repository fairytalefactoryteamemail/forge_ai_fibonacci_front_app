import 'package:hive/hive.dart';

part 'chat_message.g.dart';

@HiveType(typeId: 1)
class ChatMessage {
  @HiveField(0)
  final String? id;

  @HiveField(1)
  final String role;

  @HiveField(2)
  final String content;

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  final bool isStreaming;

  @HiveField(5)
  final String? folderPath;

  ChatMessage({
    this.id,
    required this.role,
    required this.content,
    required this.timestamp,
    this.isStreaming = false,
    this.folderPath,
  });

  // ✅ getter که همیشه یک id معتبر برمی‌گرداند
  String get effectiveId => id ?? 'msg_${timestamp.millisecondsSinceEpoch}';

  ChatMessage copyWith({
    String? id,
    String? role,
    String? content,
    DateTime? timestamp,
    bool? isStreaming,
    String? folderPath,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      role: role ?? this.role,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      isStreaming: isStreaming ?? this.isStreaming,
      folderPath: folderPath ?? this.folderPath,
    );
  }
}