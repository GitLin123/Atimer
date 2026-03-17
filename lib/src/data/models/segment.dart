import 'package:hive/hive.dart';

part 'segment.g.dart';

@HiveType(typeId: 0)
class Segment {
  const Segment({
    required this.id,
    required this.title,
    required this.targetSec,
    this.note = '',
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final int targetSec;

  @HiveField(3)
  final String note;

  Segment copyWith({String? id, String? title, int? targetSec, String? note}) {
    return Segment(
      id: id ?? this.id,
      title: title ?? this.title,
      targetSec: targetSec ?? this.targetSec,
      note: note ?? this.note,
    );
  }
}
