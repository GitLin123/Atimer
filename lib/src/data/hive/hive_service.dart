import 'package:hive_flutter/hive_flutter.dart';

import '../models/plan.dart';
import '../models/segment.dart';
import '../models/segment_actual.dart';
import '../models/session_record.dart';
import '../models/teleprompter.dart';
import '../models/teleprompter_anchor.dart';
import 'hive_boxes.dart';

class HiveService {
  static Future<void> init() async {
    await Hive.initFlutter();
    _registerAdaptersIfNeeded();

    await Hive.openBox<Plan>(HiveBoxes.plans);
    await Hive.openBox<SessionRecord>(HiveBoxes.sessionRecords);
    await Hive.openBox(HiveBoxes.settings);
  }

  static void _registerAdaptersIfNeeded() {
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

  static Box<Plan> plansBox() => Hive.box<Plan>(HiveBoxes.plans);

  static Box<SessionRecord> sessionRecordsBox() =>
      Hive.box<SessionRecord>(HiveBoxes.sessionRecords);

  static Box settingsBox() => Hive.box(HiveBoxes.settings);
}
