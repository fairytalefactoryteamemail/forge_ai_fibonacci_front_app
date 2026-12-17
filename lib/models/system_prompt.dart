import 'package:hive/hive.dart';

part 'system_prompt.g.dart';

@HiveType(typeId: 3)
class SystemPrompt {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String content;

  @HiveField(3)
  final String? modelId; // اگر null باشد، برای همه مدل‌ها

  @HiveField(4)
  final bool isActive;

  @HiveField(5)
  final DateTime createdAt;

  SystemPrompt({
    required this.id,
    required this.name,
    required this.content,
    this.modelId,
    this.isActive = false,
    required this.createdAt,
  });

  SystemPrompt copyWith({
    String? id,
    String? name,
    String? content,
    String? modelId,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return SystemPrompt(
      id: id ?? this.id,
      name: name ?? this.name,
      content: content ?? this.content,
      modelId: modelId ?? this.modelId,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}