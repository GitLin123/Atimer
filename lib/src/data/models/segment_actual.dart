import 'package:hive/hive.dart';

part 'segment_actual.g.dart';

@HiveType(typeId: 4)
class SegmentActual {
  const SegmentActual({required this.segmentId, required this.actualSec});

  @HiveField(0)
  final String segmentId;

  @HiveField(1)
  final int actualSec;

  SegmentActual copyWith({String? segmentId, int? actualSec}) {
    return SegmentActual(
      segmentId: segmentId ?? this.segmentId,
      actualSec: actualSec ?? this.actualSec,
    );
  }
}
