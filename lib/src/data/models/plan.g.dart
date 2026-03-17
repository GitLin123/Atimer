// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PlanAdapter extends TypeAdapter<Plan> {
  @override
  final int typeId = 3;

  @override
  Plan read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Plan(
      id: fields[0] as String,
      name: fields[1] as String,
      createdAtSec: fields[2] as int,
      updatedAtSec: fields[3] as int,
      totalTargetSec: fields[4] as int,
      qaTargetSec: fields[5] as int,
      segments: (fields[6] as List).cast<Segment>(),
      teleprompter: fields[7] as Teleprompter,
    );
  }

  @override
  void write(BinaryWriter writer, Plan obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.createdAtSec)
      ..writeByte(3)
      ..write(obj.updatedAtSec)
      ..writeByte(4)
      ..write(obj.totalTargetSec)
      ..writeByte(5)
      ..write(obj.qaTargetSec)
      ..writeByte(6)
      ..write(obj.segments)
      ..writeByte(7)
      ..write(obj.teleprompter);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlanAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
