import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../hive/hive_service.dart';
import '../models/session_record.dart';

final sessionRecordsRepositoryProvider = Provider<SessionRecordsRepository>((
  _,
) {
  return SessionRecordsRepository();
});

class SessionRecordsRepository {
  List<SessionRecord> listByPlanId(String planId) {
    final box = HiveService.sessionRecordsBox();
    return box.values.where((r) => r.planId == planId).toList(growable: false);
  }

  SessionRecord? getById(String id) {
    final box = HiveService.sessionRecordsBox();
    return box.get(id);
  }

  Future<void> add(SessionRecord record) async {
    final box = HiveService.sessionRecordsBox();
    await box.put(record.id, record);
  }

  Future<void> delete(String id) async {
    final box = HiveService.sessionRecordsBox();
    await box.delete(id);
  }
}
