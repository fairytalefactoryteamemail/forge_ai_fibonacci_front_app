// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'system_prompt.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SystemPromptAdapter extends TypeAdapter<SystemPrompt> {
  @override
  final int typeId = 3;

  @override
  SystemPrompt read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SystemPrompt(
      id: fields[0] as String,
      name: fields[1] as String,
      content: fields[2] as String,
      modelId: fields[3] as String?,
      isActive: fields[4] as bool,
      createdAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, SystemPrompt obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.modelId)
      ..writeByte(4)
      ..write(obj.isActive)
      ..writeByte(5)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SystemPromptAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
