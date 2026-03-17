import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/hive/hive_service.dart';
import '../../data/models/plan.dart';

final plansRepositoryProvider = Provider<PlansRepository>((ref) {
  return PlansRepository();
});

class PlansRepository {
  /// Hive box is opened in [`HiveService.init()`](../data/hive/hive_service.dart:1).
  PlansRepository();

  List<Plan> listAll() {
    final box = HiveService.plansBox();
    return box.values.toList(growable: false);
  }

  Future<void> upsert(Plan plan) async {
    final box = HiveService.plansBox();
    await box.put(plan.id, plan);
  }

  Future<void> deleteById(String id) async {
    final box = HiveService.plansBox();
    await box.delete(id);
  }

  Plan? getById(String id) {
    final box = HiveService.plansBox();
    return box.get(id);
  }
}
