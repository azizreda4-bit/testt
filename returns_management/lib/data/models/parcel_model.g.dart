// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parcel_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ParcelModelAdapter extends TypeAdapter<ParcelModel> {
  @override
  final int typeId = 0;

  @override
  ParcelModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ParcelModel(
      id: fields[0] as String,
      trackingNumber: fields[1] as String,
      barcode: fields[2] as String?,
      recipientName: fields[3] as String,
      recipientPhone: fields[4] as String?,
      recipientAddress: fields[5] as String?,
      status: fields[6] as String,
      carrier: fields[7] as String?,
      notes: fields[8] as String?,
      dateAdded: fields[9] as DateTime?,
      dateUpdated: fields[10] as DateTime?,
      dateDelivered: fields[11] as DateTime?,
      isBlacklisted: fields[12] as bool,
      weight: fields[13] as String?,
      dimensions: fields[14] as String?,
      category: fields[15] as String?,
      value: fields[16] as double?,
      imageUrl: fields[17] as String?,
      tags: (fields[18] as List?)?.cast<String>(),
      extraData: (fields[19] as Map?)?.cast<String, dynamic>(),
    );
  }

  @override
  void write(BinaryWriter writer, ParcelModel obj) {
    writer
      ..writeByte(20)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.trackingNumber)
      ..writeByte(2)
      ..write(obj.barcode)
      ..writeByte(3)
      ..write(obj.recipientName)
      ..writeByte(4)
      ..write(obj.recipientPhone)
      ..writeByte(5)
      ..write(obj.recipientAddress)
      ..writeByte(6)
      ..write(obj.status)
      ..writeByte(7)
      ..write(obj.carrier)
      ..writeByte(8)
      ..write(obj.notes)
      ..writeByte(9)
      ..write(obj.dateAdded)
      ..writeByte(10)
      ..write(obj.dateUpdated)
      ..writeByte(11)
      ..write(obj.dateDelivered)
      ..writeByte(12)
      ..write(obj.isBlacklisted)
      ..writeByte(13)
      ..write(obj.weight)
      ..writeByte(14)
      ..write(obj.dimensions)
      ..writeByte(15)
      ..write(obj.category)
      ..writeByte(16)
      ..write(obj.value)
      ..writeByte(17)
      ..write(obj.imageUrl)
      ..writeByte(18)
      ..write(obj.tags)
      ..writeByte(19)
      ..write(obj.extraData);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParcelModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
