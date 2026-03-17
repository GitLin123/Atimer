// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'teleprompter.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TeleprompterAdapter extends TypeAdapter<Teleprompter> {
  @override
  final int typeId = 2;

  @override
  Teleprompter read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Teleprompter(
      text: fields[0] as String,
      anchors: (fields[1] as List).cast<TeleprompterAnchor>(),
      fontSize: fields[2] as double,
      lineHeight: fields[3] as double,
      scrollSpeed: fields[4] as double,
    );
  }

  @override
  void write(BinaryWriter writer, Teleprompter obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.text)
      ..writeByte(1)
      ..write(obj.anchors)
      ..writeByte(2)
      ..write(obj.fontSize)
      ..writeByte(3)
      ..write(obj.lineHeight)
      ..writeByte(4)
      ..write(obj.scrollSpeed);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeleprompterAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
