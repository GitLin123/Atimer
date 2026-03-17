import '../../core/ids.dart';
import '../../data/models/segment.dart';

List<Segment> distributeEvenly({
  required List<Segment> segments,
  required int totalSec,
}) {
  if (segments.isEmpty) return segments;

  final n = segments.length;
  final base = totalSec ~/ n;
  var remainder = totalSec % n;

  return List<Segment>.generate(n, (i) {
    final add = remainder > 0 ? 1 : 0;
    if (remainder > 0) remainder--;

    return segments[i].copyWith(targetSec: base + add);
  });
}

List<Segment> buildSegmentsByWeights({
  required List<({String title, double weight})> templates,
  required int totalSec,
}) {
  if (templates.isEmpty) return const <Segment>[];

  final sumWeight = templates.fold<double>(0, (acc, t) => acc + t.weight);
  if (sumWeight <= 0) {
    // fallback: evenly
    final n = templates.length;
    final base = totalSec ~/ n;
    var rem = totalSec % n;
    return List.generate(n, (i) {
      final add = rem > 0 ? 1 : 0;
      if (rem > 0) rem--;
      return Segment(
        id: Ids.v4(),
        title: templates[i].title,
        targetSec: base + add,
      );
    });
  }

  final secs = <int>[];
  var allocated = 0;

  for (final t in templates) {
    final v = (t.weight / sumWeight) * totalSec;
    final s = v.floor();
    secs.add(s);
    allocated += s;
  }

  final remaining = totalSec - allocated;
  if (remaining > 0) {
    final fracs = <({int index, double frac})>[];
    for (var i = 0; i < templates.length; i++) {
      final v = (templates[i].weight / sumWeight) * totalSec;
      fracs.add((index: i, frac: v - v.floor()));
    }
    fracs.sort((a, b) => b.frac.compareTo(a.frac));
    for (var k = 0; k < remaining; k++) {
      final i = fracs[k % fracs.length].index;
      secs[i] = secs[i] + 1;
    }
  }

  return List.generate(templates.length, (i) {
    return Segment(id: Ids.v4(), title: templates[i].title, targetSec: secs[i]);
  });
}

List<Segment> distributeProportionally({
  required List<Segment> segments,
  required int totalSec,
}) {
  if (segments.isEmpty) return segments;

  final currentTotal = segments.fold<int>(0, (acc, s) => acc + s.targetSec);
  if (currentTotal <= 0) {
    return distributeEvenly(segments: segments, totalSec: totalSec);
  }

  final scaled = <int>[];
  var allocated = 0;

  for (final s in segments) {
    final v = (s.targetSec * totalSec) / currentTotal;
    final sec = v.floor();
    scaled.add(sec);
    allocated += sec;
  }

  // distribute remaining seconds starting from largest fractional parts
  final remaining = totalSec - allocated;
  if (remaining > 0) {
    final withFrac = <({int index, double frac})>[];
    for (var i = 0; i < segments.length; i++) {
      final v = (segments[i].targetSec * totalSec) / currentTotal;
      withFrac.add((index: i, frac: v - v.floor()));
    }
    withFrac.sort((a, b) => b.frac.compareTo(a.frac));

    for (var k = 0; k < remaining; k++) {
      final i = withFrac[k % withFrac.length].index;
      scaled[i] = scaled[i] + 1;
    }
  }

  return List<Segment>.generate(segments.length, (i) {
    return segments[i].copyWith(targetSec: scaled[i]);
  });
}
