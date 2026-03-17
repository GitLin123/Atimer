import '../../data/models/plan.dart';

class PlanValidationResult {
  const PlanValidationResult({
    required this.sumSegmentsSec,
    required this.totalTargetSec,
  });

  final int sumSegmentsSec;
  final int totalTargetSec;

  bool get isMismatch => sumSegmentsSec != totalTargetSec;
  int get diffSec => sumSegmentsSec - totalTargetSec;
}

PlanValidationResult validatePlanTargets(Plan plan) {
  final sum = plan.segments.fold<int>(0, (acc, s) => acc + s.targetSec);
  return PlanValidationResult(
    sumSegmentsSec: sum,
    totalTargetSec: plan.totalTargetSec,
  );
}
