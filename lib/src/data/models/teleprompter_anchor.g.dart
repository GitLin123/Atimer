// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'teleprompter_anchor.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TeleprompterAnchorAdapter extends TypeAdapter<TeleprompterAnchor> {
  @override
  final int typeId = 1;

  @override
  TeleprompterAnchor read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TeleprompterAnchor(
      segmentId: fields[0] as String,
      charIndex: fields[1] as int,
    );
  }

  @override
  void write(BinaryWriter writer, TeleprompterAnchor obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.segmentId)
      ..writeByte(1)
      ..write(obj.charIndex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeleprompterAnchorAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
