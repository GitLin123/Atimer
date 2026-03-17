import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:defense_timer/src/data/models/plan.dart';
import 'package:defense_timer/src/data/models/segment.dart';
import 'package:defense_timer/src/data/models/session_record.dart';
import 'package:defense_timer/src/data/models/teleprompter.dart';
import 'package:defense_timer/src/domain/defense/pacing.dart';
import 'package:defense_timer/src/presentation/controllers/defense_controller.dart';
import 'package:defense_timer/src/presentation/pages/defense_mode_page.dart';

void main() {
  testWidgets('DefenseMode page smoke test', (tester) async {
    await tester.pump();

    final plan = Plan(
      id: 'test-plan',
      name: 'Test Plan',
      createdAtSec: 0,
      updatedAtSec: 0,
      totalTargetSec: 180,
      qaTargetSec: 0,
      segments: const [
        Segment(id: '1', title: 'A', targetSec: 60),
        Segment(id: '2', title: 'B', targetSec: 60),
        Segment(id: '3', title: 'C', targetSec: 60),
      ],
      teleprompter: const Teleprompter(),
    );

    final controller = _FakeDefenseController(plan);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [defenseControllerProvider.overrideWith(() => controller)],
        child: const MaterialApp(home: DefenseModePage(planId: 'test-plan')),
      ),
    );

    // 等待自动开始
    await tester.pump();
    await tester.pump();

    // 验证初始状态
    final state = controller.state;
    expect(state.planId, 'test-plan');
    expect(state.isRunning, true);
    expect(state.currentSegmentIndex, 0);
    expect(state.totalElapsed, Duration.zero);
    expect(state.currentSegmentElapsed, Duration.zero);
    expect(state.finished, false);

    // 验证 pause/resume
    expect(find.text('暂停'), findsOneWidget);
    await tester.tap(find.text('暂停'));
    await tester.pump();
    expect(controller.state.isRunning, false);

    await tester.tap(find.text('继续'));
    await tester.pump();
    expect(controller.state.isRunning, true);

    // 验证段落切换
    await tester.tap(find.text('下一段'));
    await tester.pump();
    expect(controller.state.currentSegmentIndex, 1);

    await tester.tap(find.text('上一段'));
    await tester.pump();
    expect(controller.state.currentSegmentIndex, 0);

    // 验证结束
    await tester.tap(find.text('结束'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '结束'));
    await tester.pumpAndSettle();
    expect(controller.state.finished, true);
  });
}

class _FakeDefenseController extends DefenseController {
  _FakeDefenseController(this.plan) : super(plan.id);

  final Plan plan;

  @override
  DefenseState build() {
    return DefenseState(
      planId: plan.id,
      plan: plan,
      isRunning: false,
      currentSegmentIndex: 0,
      totalElapsed: Duration.zero,
      currentSegmentElapsed: Duration.zero,
      pacing: const PacingResult(status: PacingStatus.onTrack, diffRatio: 0),
      thresholdRatio: 0.05,
      autoAdvance: false,
      totalCountdownMode: true,
      finished: false,
    );
  }

  @override
  void start() {
    state = state.copyWith(isRunning: true);
  }

  @override
  void pause() {
    state = state.copyWith(isRunning: false);
  }

  @override
  void nextSegment({bool auto = false}) {
    final idx = state.currentSegmentIndex + 1;
    state = state.copyWith(currentSegmentIndex: idx);
  }

  @override
  void prevSegment() {
    final idx = state.currentSegmentIndex - 1;
    state = state.copyWith(currentSegmentIndex: idx);
  }

  @override
  Future<SessionRecord?> endSession() async {
    state = state.copyWith(finished: true);
    return null;
  }
}
