import 'package:hive/hive.dart';

import 'teleprompter_anchor.dart';

part 'teleprompter.g.dart';

@HiveType(typeId: 2)
class Teleprompter {
  const Teleprompter({
    this.text = '',
    this.anchors = const <TeleprompterAnchor>[],
    this.fontSize = 28,
    this.lineHeight = 1.4,
    this.scrollSpeed = 1.0,
  });

  @HiveField(0)
  final String text;

  @HiveField(1)
  final List<TeleprompterAnchor> anchors;

  @HiveField(2)
  final double fontSize;

  @HiveField(3)
  final double lineHeight;

  @HiveField(4)
  final double scrollSpeed;

  Teleprompter copyWith({
    String? text,
    List<TeleprompterAnchor>? anchors,
    double? fontSize,
    double? lineHeight,
    double? scrollSpeed,
  }) {
    return Teleprompter(
      text: text ?? this.text,
      anchors: anchors ?? this.anchors,
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      scrollSpeed: scrollSpeed ?? this.scrollSpeed,
    );
  }
}
