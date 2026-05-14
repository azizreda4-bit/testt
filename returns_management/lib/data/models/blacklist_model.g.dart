// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blacklist_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BlacklistModelAdapter extends TypeAdapter<BlacklistModel> {
  @override
  final int typeId = 2;

  @override
  BlacklistModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BlacklistModel(
      id: fields[0] as String,
      value: fields[1] as String,
      type: fields[2] as String,
      reason: fields[3] as String?,
      dateAdded: fields[4] as DateTime?,
      addedBy: fields[5] as String?,
      isActive: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, BlacklistModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.value)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.reason)
      ..writeByte(4)
      ..write(obj.dateAdded)
      ..writeByte(5)
      ..write(obj.addedBy)
      ..writeByte(6)
      ..write(obj.isActive);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlacklistModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
