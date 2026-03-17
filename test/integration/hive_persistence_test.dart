import 'dart:io';

import 'package:test/test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:defense_timer/src/data/hive/hive_boxes.dart';
import 'package:defense_timer/src/data/models/plan.dart';
import 'package:defense_timer/src/data/models/segment.dart';
import 'package:defense_timer/src/data/models/segment_actual.dart';
import 'package:defense_timer/src/data/models/session_record.dart';
import 'package:defense_timer/src/data/models/teleprompter.dart';
import 'package:defense_timer/src/data/models/teleprompter_anchor.dart';

void main() async {
  test('Hive persistence integration', () async {

    // 初始化 Hive（避免依赖平台通道）
    final dir = await Directory.systemTemp.createTemp('defense_timer_hive_');
    Hive.init(dir.path);
    _registerAdaptersIfNeeded();

    await Hive.openBox<Plan>(HiveBoxes.plans);
    await Hive.openBox<SessionRecord>(HiveBoxes.sessionRecords);

    final planBox = Hive.box<Plan>(HiveBoxes.plans);
    final recordBox = Hive.box<SessionRecord>(HiveBoxes.sessionRecords);

    // 清理
    await planBox.clear();
    await recordBox.clear();

    // 写入 Plan
    final plan = Plan(
      id: 'p1',
      name: 'Test Plan',
      createdAtSec: 0,
      updatedAtSec: 0,
      totalTargetSec: 180,
      qaTargetSec: 0,
      segments: const [
        Segment(id: 's1', title: 'A', targetSec: 60),
        Segment(id: 's2', title: 'B', targetSec: 60),
        Segment(id: 's3', title: 'C', targetSec: 60),
      ],
      teleprompter: const Teleprompter(),
    );
    await planBox.put('p1', plan);

    // 写入 SessionRecord
    final record = SessionRecord(
      id: 'r1',
      planId: 'p1',
      startedAtSec: 1000,
      endedAtSec: 2000,
      segmentActualSec: const [
        SegmentActual(segmentId: 's1', actualSec: 55),
        SegmentActual(segmentId: 's2', actualSec: 65),
        SegmentActual(segmentId: 's3', actualSec: 60),
      ],
      totalActualSec: 180,
      notes: '',
    );
    await recordBox.put('r1', record);

    // 验证读取
    final readPlan = planBox.get('p1');
    expect(readPlan?.id, 'p1');
    expect(readPlan?.name, 'Test Plan');
    expect(readPlan?.totalTargetSec, 180);

    final readRecord = recordBox.get('r1');
    expect(readRecord?.id, 'r1');
    expect(readRecord?.planId, 'p1');
    expect(readRecord?.totalActualSec, 180);

    // 清理
    await planBox.clear();
    await recordBox.clear();

    // 关闭 Hive
    await Hive.close();
    await dir.delete(recursive: true);
  });
}

void _registerAdaptersIfNeeded() {
  if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(SegmentAdapter());
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(TeleprompterAnchorAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(TeleprompterAdapter());
  }
  if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(PlanAdapter());
  if (!Hive.isAdapterRegistered(4)) {
    Hive.registerAdapter(SegmentActualAdapter());
  }
  if (!Hive.isAdapterRegistered(5)) {
    Hive.registerAdapter(SessionRecordAdapter());
  }
}
