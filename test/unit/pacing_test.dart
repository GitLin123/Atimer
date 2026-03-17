import 'package:flutter_test/flutter_test.dart';

import 'package:defense_timer/src/data/models/plan.dart';
import 'package:defense_timer/src/data/models/segment.dart';
import 'package:defense_timer/src/data/models/teleprompter.dart';
import 'package:defense_timer/src/domain/defense/pacing.dart';

void main() {
  testWidgets('Pacing algorithm', (tester) async {
    await tester.pump();

    // onTrack
    final onTrack = computePacing(
      plan: _mockPlan(totalTargetSec: 180),
      currentSegmentIndex: 0,
      totalElapsed: const Duration(seconds: 30),
      currentSegmentElapsed: const Duration(seconds: 30),
      thresholdRatio: 0.05,
    );
    expect(onTrack.status, PacingStatus.onTrack);
    expect(onTrack.diffRatio, closeTo(0.0, 1e-6));

    // fast
    final fast = computePacing(
      plan: _mockPlan(totalTargetSec: 180),
      currentSegmentIndex: 1,
      totalElapsed: const Duration(seconds: 50),
      currentSegmentElapsed: const Duration(seconds: 10),
      thresholdRatio: 0.05,
    );
    expect(fast.status, PacingStatus.fast);
    expect(fast.diffRatio, lessThan(0));

    // slow
    final slow = computePacing(
      plan: _mockPlan(totalTargetSec: 180),
      currentSegmentIndex: 0,
      totalElapsed: const Duration(seconds: 90),
      currentSegmentElapsed: const Duration(seconds: 90),
      thresholdRatio: 0.05,
    );
    expect(slow.status, PacingStatus.slow);
    expect(slow.diffRatio, greaterThan(0));
  });
}

Plan _mockPlan({required int totalTargetSec}) {
  return Plan(
    id: 'test',
    name: 'Test Plan',
    createdAtSec: 0,
    updatedAtSec: 0,
    totalTargetSec: totalTargetSec,
    qaTargetSec: 0,
    segments: List.generate(
      3,
      (i) => Segment(
        id: 'seg$i',
        title: 'Segment $i',
        targetSec: totalTargetSec ~/ 3,
      ),
    ),
    teleprompter: const Teleprompter(),
  );
}
