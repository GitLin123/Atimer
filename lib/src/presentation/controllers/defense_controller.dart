import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart' as vibration;

import '../../core/ids.dart';
import '../../core/time.dart';
import '../../data/models/plan.dart';
import '../../data/models/segment_actual.dart';
import '../../data/models/session_record.dart';
import '../../data/repositories/plans_repository.dart';
import '../../data/repositories/session_records_repository.dart';
import '../../domain/defense/pacing.dart';

final defenseControllerProvider =
    NotifierProvider.family<DefenseController, DefenseState, String>(
      DefenseController.new,
    );

class DefenseState {
  const DefenseState({
    required this.planId,
    required this.plan,
    required this.isRunning,
    required this.currentSegmentIndex,
    required this.totalElapsed,
    required this.currentSegmentElapsed,
    required this.pacing,
    required this.thresholdRatio,
    required this.autoAdvance,
    required this.totalCountdownMode,
    required this.finished,
  });

  final String planId;
  final Plan? plan;
  final bool isRunning;
  final int currentSegmentIndex;
  final Duration totalElapsed;
  final Duration currentSegmentElapsed;
  final PacingResult pacing;

  /// 0.03 / 0.05 / 0.08
  final double thresholdRatio;

  final bool autoAdvance;

  /// true: show remaining, false: show elapsed
  final bool totalCountdownMode;

  final bool finished;

  SegmentActual? currentSegmentActualPreview() {
    final p = plan;
    if (p == null) return null;
    if (currentSegmentIndex < 0 || currentSegmentIndex >= p.segments.length) {
      return null;
    }
    return SegmentActual(
      segmentId: p.segments[currentSegmentIndex].id,
      actualSec: currentSegmentElapsed.inSeconds,
    );
  }

  DefenseState copyWith({
    Plan? plan,
    bool? isRunning,
    int? currentSegmentIndex,
    Duration? totalElapsed,
    Duration? currentSegmentElapsed,
    PacingResult? pacing,
    double? thresholdRatio,
    bool? autoAdvance,
    bool? totalCountdownMode,
    bool? finished,
  }) {
    return DefenseState(
      planId: planId,
      plan: plan ?? this.plan,
      isRunning: isRunning ?? this.isRunning,
      currentSegmentIndex: currentSegmentIndex ?? this.currentSegmentIndex,
      totalElapsed: totalElapsed ?? this.totalElapsed,
      currentSegmentElapsed:
          currentSegmentElapsed ?? this.currentSegmentElapsed,
      pacing: pacing ?? this.pacing,
      thresholdRatio: thresholdRatio ?? this.thresholdRatio,
      autoAdvance: autoAdvance ?? this.autoAdvance,
      totalCountdownMode: totalCountdownMode ?? this.totalCountdownMode,
      finished: finished ?? this.finished,
    );
  }
}

class DefenseController extends Notifier<DefenseState> {
  DefenseController(this.planId);

  final String planId;

  final Stopwatch _totalSw = Stopwatch();
  final Stopwatch _segmentSw = Stopwatch();
  Timer? _timer;

  /// segmentId -> actualSec
  final Map<String, int> _segmentActual = <String, int>{};

  /// segmentId -> notified markers
  final Map<String, Set<String>> _segmentNotified = <String, Set<String>>{};

  int? _startAtSec;

  /// total strong end notification once
  bool _notifiedTotalEnd = false;

  /// overtime light reminder ticker
  int _lastOvertimeNotifySec = 0;

  /// sound (optional). MVP: no assets yet; keep instance for later.
  final AudioPlayer _player = AudioPlayer();

  @override
  DefenseState build() {
    final plan = ref.read(plansRepositoryProvider).getById(planId);

    final init = DefenseState(
      planId: planId,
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

    ref.onDispose(() {
      _timer?.cancel();
      _player.dispose();
    });

    return init;
  }

  void toggleTotalMode() {
    state = state.copyWith(totalCountdownMode: !state.totalCountdownMode);
  }

  void setThresholdRatio(double v) {
    state = state.copyWith(thresholdRatio: v);
  }

  void setAutoAdvance(bool v) {
    state = state.copyWith(autoAdvance: v);
  }

  void start() {
    if (state.finished) return;
    if (state.plan == null) return;
    if (state.isRunning) return;

    _startAtSec ??= nowEpochSec();

    _totalSw.start();
    _segmentSw.start();

    state = state.copyWith(isRunning: true);

    _timer ??= Timer.periodic(const Duration(milliseconds: 200), (_) {
      _tick();
    });
  }

  void pause() {
    if (!state.isRunning) return;
    _totalSw.stop();
    _segmentSw.stop();
    state = state.copyWith(isRunning: false);
  }

  void reset() {
    _timer?.cancel();
    _timer = null;

    _totalSw
      ..stop()
      ..reset();
    _segmentSw
      ..stop()
      ..reset();

    _segmentActual.clear();
    _segmentNotified.clear();
    _startAtSec = null;
    _notifiedTotalEnd = false;
    _lastOvertimeNotifySec = 0;

    state = state.copyWith(
      isRunning: false,
      currentSegmentIndex: 0,
      totalElapsed: Duration.zero,
      currentSegmentElapsed: Duration.zero,
      finished: false,
      pacing: const PacingResult(status: PacingStatus.onTrack, diffRatio: 0),
    );
  }

  void prevSegment() {
    final p = state.plan;
    if (p == null) return;
    if (state.currentSegmentIndex <= 0) return;

    _finalizeCurrentSegment();

    _segmentSw
      ..stop()
      ..reset();

    if (state.isRunning) {
      _segmentSw.start();
    }

    state = state.copyWith(currentSegmentIndex: state.currentSegmentIndex - 1);
  }

  void nextSegment({bool auto = false}) {
    final p = state.plan;
    if (p == null) return;

    if (state.currentSegmentIndex >= p.segments.length - 1) {
      // last segment: no next
      if (auto) {
        // do nothing
      }
      return;
    }

    _finalizeCurrentSegment();

    _segmentSw
      ..stop()
      ..reset();

    if (state.isRunning) {
      _segmentSw.start();
    }

    state = state.copyWith(currentSegmentIndex: state.currentSegmentIndex + 1);
  }

  Future<SessionRecord?> endSession() async {
    final p = state.plan;
    if (p == null) return null;

    _finalizeCurrentSegment();

    final startedAt = _startAtSec ?? nowEpochSec();
    final endedAt = nowEpochSec();

    final segmentActualSec = <SegmentActual>[];
    for (final s in p.segments) {
      final v = _segmentActual[s.id] ?? 0;
      segmentActualSec.add(SegmentActual(segmentId: s.id, actualSec: v));
    }

    final record = SessionRecord(
      id: Ids.v4(),
      planId: p.id,
      startedAtSec: startedAt,
      endedAtSec: endedAt,
      segmentActualSec: segmentActualSec,
      totalActualSec: state.totalElapsed.inSeconds,
      notes: '',
    );

    await ref.read(sessionRecordsRepositoryProvider).add(record);

    pause();
    state = state.copyWith(finished: true);

    return record;
  }

  void _finalizeCurrentSegment() {
    final p = state.plan;
    if (p == null) return;
    if (state.currentSegmentIndex < 0 ||
        state.currentSegmentIndex >= p.segments.length) {
      return;
    }

    final segId = p.segments[state.currentSegmentIndex].id;
    final prev = _segmentActual[segId] ?? 0;
    _segmentActual[segId] = prev + state.currentSegmentElapsed.inSeconds;
  }

  void _tick() {
    final p = state.plan;
    if (p == null) return;

    final totalElapsed = _totalSw.elapsed;
    final segElapsed = _segmentSw.elapsed;

    final pacing = computePacing(
      plan: p,
      currentSegmentIndex: state.currentSegmentIndex,
      totalElapsed: totalElapsed,
      currentSegmentElapsed: segElapsed,
      thresholdRatio: state.thresholdRatio,
    );

    state = state.copyWith(
      totalElapsed: totalElapsed,
      currentSegmentElapsed: segElapsed,
      pacing: pacing,
    );

    _handleReminders(p, totalElapsed, segElapsed);

    if (state.autoAdvance) {
      final idx = state.currentSegmentIndex;
      if (idx >= 0 && idx < p.segments.length) {
        final target = p.segments[idx].targetSec;
        if (target > 0 && segElapsed.inSeconds >= target) {
          nextSegment(auto: true);
        }
      }
    }
  }

  void _handleReminders(Plan p, Duration totalElapsed, Duration segElapsed) {
    final idx = state.currentSegmentIndex;
    if (idx < 0 || idx >= p.segments.length) return;

    final seg = p.segments[idx];
    final segTarget = seg.targetSec;

    if (segTarget > 0) {
      final remain = segTarget - segElapsed.inSeconds;
      final set = _segmentNotified.putIfAbsent(seg.id, () => <String>{});

      if (remain <= 30 && !set.contains('30')) {
        set.add('30');
        _lightNotify();
      }
      if (remain <= 10 && !set.contains('10')) {
        set.add('10');
        _lightNotify();
      }
      if (remain <= 0 && !set.contains('end')) {
        set.add('end');
        _strongNotify();
      }
    }

    // total end
    final totalTarget = p.totalTargetSec;
    if (totalTarget > 0) {
      final remainTotal = totalTarget - totalElapsed.inSeconds;
      if (remainTotal <= 0 && !_notifiedTotalEnd) {
        _notifiedTotalEnd = true;
        _strongNotify();
      }

      // overtime every 15s
      if (remainTotal < 0) {
        final over = -remainTotal;
        if (over - _lastOvertimeNotifySec >= 15) {
          _lastOvertimeNotifySec = over;
          _lightNotify();
        }
      }
    }
  }

  void _lightNotify() {
    // MVP: vibration only
    // Future: add sound via audioplayers asset.
    // ignore: discarded_futures
    _tryVibrate(durationMs: 80);
  }

  void _strongNotify() {
    // ignore: discarded_futures
    _tryVibrate(durationMs: 300);
  }

  Future<void> _tryVibrate({required int durationMs}) async {
    // vibration plugin can throw on simulator / tests
    try {
      final has = await vibration.Vibration.hasVibrator();
      if (!has) return;

      await vibration.Vibration.vibrate(duration: durationMs);
    } catch (_) {
      // ignore
    }
  }
}
