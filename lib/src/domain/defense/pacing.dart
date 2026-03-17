import '../../data/models/plan.dart';

enum PacingStatus { fast, onTrack, slow }

class PacingResult {
  const PacingResult({required this.status, required this.diffRatio});

  final PacingStatus status;

  /// actualProgress - targetProgress, range roughly [-1, 1]
  final double diffRatio;
}

/// PRD: 目标进度 vs 实际进度。
///
/// - actualProgress = elapsed / totalTarget
/// - targetProgress = (sumPrevTargets + min(currentSegmentElapsed, currentTarget)) / totalTarget
///
/// thresholdRatio: 0.03 / 0.05 / 0.08
PacingResult computePacing({
  required Plan plan,
  required int currentSegmentIndex,
  required Duration totalElapsed,
  required Duration currentSegmentElapsed,
  required double thresholdRatio,
}) {
  final totalTarget = plan.totalTargetSec;
  if (totalTarget <= 0) {
    return const PacingResult(status: PacingStatus.onTrack, diffRatio: 0);
  }

  final elapsedSec = totalElapsed.inMilliseconds / 1000.0;
  final actualProgress = (elapsedSec / totalTarget).clamp(0.0, 2.0);

  final prevTarget = plan.segments
      .take(currentSegmentIndex.clamp(0, plan.segments.length))
      .fold<int>(0, (acc, s) => acc + s.targetSec);

  final curTarget =
      (currentSegmentIndex >= 0 && currentSegmentIndex < plan.segments.length)
      ? plan.segments[currentSegmentIndex].targetSec
      : 0;

  final curElapsedSec = currentSegmentElapsed.inMilliseconds / 1000.0;
  final curContribution = curTarget <= 0
      ? 0.0
      : curElapsedSec.clamp(0.0, curTarget.toDouble());

  final targetProgress = ((prevTarget + curContribution) / totalTarget).clamp(
    0.0,
    2.0,
  );

  final diff = actualProgress - targetProgress;

  if (diff > thresholdRatio) {
    return PacingResult(status: PacingStatus.slow, diffRatio: diff);
  }
  if (diff < -thresholdRatio) {
    return PacingResult(status: PacingStatus.fast, diffRatio: diff);
  }
  return PacingResult(status: PacingStatus.onTrack, diffRatio: diff);
}
