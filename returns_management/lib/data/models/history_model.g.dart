// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HistoryModelAdapter extends TypeAdapter<HistoryModel> {
  @override
  final int typeId = 1;

  @override
  HistoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HistoryModel(
      id: fields[0] as String,
      parcelId: fields[1] as String,
      trackingNumber: fields[2] as String,
      action: fields[3] as String,
      oldStatus: fields[4] as String?,
      newStatus: fields[5] as String?,
      performedBy: fields[6] as String?,
      timestamp: fields[7] as DateTime?,
      notes: fields[8] as String?,
      changes: (fields[9] as Map?)?.cast<String, dynamic>(),
    );
  }

  @override
  void write(BinaryWriter writer, HistoryModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.parcelId)
      ..writeByte(2)
      ..write(obj.trackingNumber)
      ..writeByte(3)
      ..write(obj.action)
      ..writeByte(4)
      ..write(obj.oldStatus)
      ..writeByte(5)
      ..write(obj.newStatus)
      ..writeByte(6)
      ..write(obj.performedBy)
      ..writeByte(7)
      ..write(obj.timestamp)
      ..writeByte(8)
      ..write(obj.notes)
      ..writeByte(9)
      ..write(obj.changes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HistoryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
