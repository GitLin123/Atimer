import 'package:hive/hive.dart';

part 'teleprompter_anchor.g.dart';

@HiveType(typeId: 1)
class TeleprompterAnchor {
  const TeleprompterAnchor({required this.segmentId, required this.charIndex});

  @HiveField(0)
  final String segmentId;

  @HiveField(1)
  final int charIndex;

  TeleprompterAnchor copyWith({String? segmentId, int? charIndex}) {
    return TeleprompterAnchor(
      segmentId: segmentId ?? this.segmentId,
      charIndex: charIndex ?? this.charIndex,
    );
  }
}
