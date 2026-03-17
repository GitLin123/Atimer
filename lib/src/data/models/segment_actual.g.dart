// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'segment_actual.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SegmentActualAdapter extends TypeAdapter<SegmentActual> {
  @override
  final int typeId = 4;

  @override
  SegmentActual read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SegmentActual(
      segmentId: fields[0] as String,
      actualSec: fields[1] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SegmentActual obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.segmentId)
      ..writeByte(1)
      ..write(obj.actualSec);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SegmentActualAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
