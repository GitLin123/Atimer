import 'package:hive/hive.dart';

import 'segment_actual.dart';

part 'session_record.g.dart';

@HiveType(typeId: 5)
class SessionRecord {
  const SessionRecord({
    required this.id,
    required this.planId,
    required this.startedAtSec,
    required this.endedAtSec,
    required this.segmentActualSec,
    required this.totalActualSec,
    this.notes = '',
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String planId;

  /// Unix epoch seconds.
  @HiveField(2)
  final int startedAtSec;

  /// Unix epoch seconds.
  @HiveField(3)
  final int endedAtSec;

  @HiveField(4)
  final List<SegmentActual> segmentActualSec;

  @HiveField(5)
  final int totalActualSec;

  @HiveField(6)
  final String notes;

  SessionRecord copyWith({
    String? id,
    String? planId,
    int? startedAtSec,
    int? endedAtSec,
    List<SegmentActual>? segmentActualSec,
    int? totalActualSec,
    String? notes,
  }) {
    return SessionRecord(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      startedAtSec: startedAtSec ?? this.startedAtSec,
      endedAtSec: endedAtSec ?? this.endedAtSec,
      segmentActualSec: segmentActualSec ?? this.segmentActualSec,
      totalActualSec: totalActualSec ?? this.totalActualSec,
      notes: notes ?? this.notes,
    );
  }
}
