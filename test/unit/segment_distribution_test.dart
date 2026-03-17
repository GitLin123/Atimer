import 'package:flutter_test/flutter_test.dart';

import 'package:defense_timer/src/data/models/segment.dart';
import 'package:defense_timer/src/domain/plans/segment_distribution.dart';

void main() {
  testWidgets('Segment distribution algorithms', (tester) async {
    await tester.pump();

    // distributeEvenly
    final even = distributeEvenly(
      segments: const [
        Segment(id: '1', title: 'A', targetSec: 60),
        Segment(id: '2', title: 'B', targetSec: 60),
        Segment(id: '3', title: 'C', targetSec: 60),
      ],
      totalSec: 180,
    );
    expect(even[0].targetSec, 60);
    expect(even[1].targetSec, 60);
    expect(even[2].targetSec, 60);

    // distributeProportionally
    final prop = distributeProportionally(
      segments: const [
        Segment(id: '1', title: 'A', targetSec: 60),
        Segment(id: '2', title: 'B', targetSec: 60),
        Segment(id: '3', title: 'C', targetSec: 60),
      ],
      totalSec: 180,
    );
    expect(prop[0].targetSec, 60);
    expect(prop[1].targetSec, 60);
    expect(prop[2].targetSec, 60);
  });
}
