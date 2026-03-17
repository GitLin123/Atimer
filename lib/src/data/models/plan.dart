import 'package:hive/hive.dart';

import 'segment.dart';
import 'teleprompter.dart';

part 'plan.g.dart';

@HiveType(typeId: 3)
class Plan {
  const Plan({
    required this.id,
    required this.name,
    required this.createdAtSec,
    required this.updatedAtSec,
    required this.totalTargetSec,
    this.qaTargetSec = 0,
    this.segments = const <Segment>[],
    this.teleprompter = const Teleprompter(),
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  /// Unix epoch seconds.
  @HiveField(2)
  final int createdAtSec;

  /// Unix epoch seconds.
  @HiveField(3)
  final int updatedAtSec;

  @HiveField(4)
  final int totalTargetSec;

  @HiveField(5)
  final int qaTargetSec;

  @HiveField(6)
  final List<Segment> segments;

  @HiveField(7)
  final Teleprompter teleprompter;

  Plan copyWith({
    String? id,
    String? name,
    int? createdAtSec,
    int? updatedAtSec,
    int? totalTargetSec,
    int? qaTargetSec,
    List<Segment>? segments,
    Teleprompter? teleprompter,
  }) {
    return Plan(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAtSec: createdAtSec ?? this.createdAtSec,
      updatedAtSec: updatedAtSec ?? this.updatedAtSec,
      totalTargetSec: totalTargetSec ?? this.totalTargetSec,
      qaTargetSec: qaTargetSec ?? this.qaTargetSec,
      segments: segments ?? this.segments,
      teleprompter: teleprompter ?? this.teleprompter,
    );
  }
}
