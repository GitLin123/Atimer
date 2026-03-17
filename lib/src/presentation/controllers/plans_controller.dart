import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ids.dart';
import '../../core/time.dart';
import '../../data/models/plan.dart';
import '../../data/models/segment.dart';
import '../../data/models/teleprompter.dart';
import '../../data/repositories/plans_repository.dart';
import '../../domain/plans/segment_distribution.dart';
import '../../domain/templates/template_models.dart';

final plansControllerProvider = NotifierProvider<PlansController, PlansState>(
  PlansController.new,
);

class PlansState {
  const PlansState({
    required this.plans,
    this.selectedPlanId,
    this.isLoading = false,
  });

  final List<Plan> plans;
  final String? selectedPlanId;
  final bool isLoading;

  Plan? get selectedPlan {
    final id = selectedPlanId;
    if (id == null) return null;
    for (final p in plans) {
      if (p.id == id) return p;
    }
    return null;
  }

  PlansState copyWith({
    List<Plan>? plans,
    String? selectedPlanId,
    bool? isLoading,
  }) {
    return PlansState(
      plans: plans ?? this.plans,
      selectedPlanId: selectedPlanId ?? this.selectedPlanId,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class PlansController extends Notifier<PlansState> {
  @override
  PlansState build() {
    final repo = ref.read(plansRepositoryProvider);
    return PlansState(plans: repo.listAll());
  }

  PlansRepository get _repo => ref.read(plansRepositoryProvider);

  void refresh() {
    state = state.copyWith(plans: _repo.listAll());
  }

  Future<Plan> createPlanFromTemplate({
    required PlanTemplate template,
    required int totalMinutes,
  }) async {
    final totalSec = totalMinutes * 60;

    final segments = buildSegmentsByWeights(
      templates: template.segments
          .map((s) => (title: s.title, weight: s.weight))
          .toList(growable: false),
      totalSec: totalSec,
    );

    return createEmptyPlan(
      name: '${template.title} $totalMinutes分钟',
      totalTargetSec: totalSec,
      segments: segments,
    );
  }

  Future<Plan> createEmptyPlan({
    required String name,
    required int totalTargetSec,
    required List<Segment> segments,
  }) async {
    final now = nowEpochSec();
    final plan = Plan(
      id: Ids.v4(),
      name: name,
      createdAtSec: now,
      updatedAtSec: now,
      totalTargetSec: totalTargetSec,
      qaTargetSec: 0,
      segments: segments,
      teleprompter: const Teleprompter(),
    );

    await _repo.upsert(plan);
    refresh();
    state = state.copyWith(selectedPlanId: plan.id);
    return plan;
  }

  Future<void> updatePlan(Plan plan) async {
    final now = nowEpochSec();
    await _repo.upsert(plan.copyWith(updatedAtSec: now));
    refresh();
  }

  Future<void> deletePlan(String id) async {
    await _repo.deleteById(id);
    refresh();
    if (state.selectedPlanId == id) {
      state = state.copyWith(selectedPlanId: null);
    }
  }

  void selectPlan(String? id) {
    state = state.copyWith(selectedPlanId: id);
  }
}
