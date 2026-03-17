import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../app/router.dart';
import '../../core/duration_format.dart';
import '../../domain/defense/pacing.dart';
import '../controllers/defense_controller.dart';

class DefenseModePage extends ConsumerStatefulWidget {
  const DefenseModePage({super.key, required this.planId});

  final String planId;

  @override
  ConsumerState<DefenseModePage> createState() => _DefenseModePageState();
}

class _DefenseModePageState extends ConsumerState<DefenseModePage> {
  @override
  void initState() {
    super.initState();
    // 常亮（在测试/模拟器可能抛 MissingPluginException）
    // ignore: discarded_futures
    () async {
      try {
        await WakelockPlus.enable();
      } catch (_) {
        // ignore
      }
    }();

    // 自动开始（更符合计时器直觉）；用户也可手动暂停。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(defenseControllerProvider(widget.planId).notifier).start();
    });
  }

  @override
  void dispose() {
    // ignore: discarded_futures
    () async {
      try {
        await WakelockPlus.disable();
      } catch (_) {
        // ignore
      }
    }();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(defenseControllerProvider(widget.planId));
    final controller = ref.read(
      defenseControllerProvider(widget.planId).notifier,
    );

    final plan = state.plan;
    if (plan == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('答辩模式')),
        body: const Center(child: Text('计划不存在或已被删除')),
      );
    }

    final idx = state.currentSegmentIndex;
    final seg = (idx >= 0 && idx < plan.segments.length)
        ? plan.segments[idx]
        : null;

    final totalTarget = plan.totalTargetSec;
    final totalRemainSec = totalTarget - state.totalElapsed.inSeconds;
    final totalDisplay = state.totalCountdownMode
        ? formatMmSs(totalRemainSec)
        : formatMmSs(state.totalElapsed.inSeconds);

    final segTarget = seg?.targetSec ?? 0;
    final segRemainSec = segTarget - state.currentSegmentElapsed.inSeconds;
    final segDisplay = segTarget > 0
        ? formatMmSs(segRemainSec)
        : formatMmSs(state.currentSegmentElapsed.inSeconds);

    final pacingText = switch (state.pacing.status) {
      PacingStatus.fast => '偏快（内容可能没讲够）',
      PacingStatus.slow => '偏慢（可能超时）',
      PacingStatus.onTrack => '节奏正常',
    };

    final pacingColor = switch (state.pacing.status) {
      PacingStatus.fast => Colors.blue,
      PacingStatus.slow => Colors.red,
      PacingStatus.onTrack => Colors.green,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('答辩模式'),
        actions: [
          IconButton(
            tooltip: state.totalCountdownMode ? '切换为已用' : '切换为剩余',
            icon: const Icon(Icons.swap_horiz),
            onPressed: controller.toggleTotalMode,
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'thr_3':
                  controller.setThresholdRatio(0.03);
                  break;
                case 'thr_5':
                  controller.setThresholdRatio(0.05);
                  break;
                case 'thr_8':
                  controller.setThresholdRatio(0.08);
                  break;
                case 'auto_on':
                  controller.setAutoAdvance(true);
                  break;
                case 'auto_off':
                  controller.setAutoAdvance(false);
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'thr_3', child: Text('阈值 3%（更敏感）')),
              const PopupMenuItem(value: 'thr_5', child: Text('阈值 5%（默认）')),
              const PopupMenuItem(value: 'thr_8', child: Text('阈值 8%（更宽松）')),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: state.autoAdvance ? 'auto_off' : 'auto_on',
                child: Text(state.autoAdvance ? '关闭自动切段' : '开启自动切段'),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _BigTimerCard(
                label: '总计时',
                value: totalDisplay,
                emphasis: totalRemainSec <= 0,
              ),
              const SizedBox(height: 12),
              _BigTimerCard(
                label: seg == null ? '当前段落' : seg.title,
                value: segDisplay,
                emphasis: segRemainSec <= 0 && segTarget > 0,
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: pacingColor.withValues(alpha: 0.12),
                ),
                child: Text(
                  pacingText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: pacingColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: idx > 0 ? controller.prevSegment : null,
                      child: const Text('上一段'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: state.isRunning
                          ? controller.pause
                          : controller.start,
                      child: Text(state.isRunning ? '暂停' : '继续'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: (idx < plan.segments.length - 1)
                          ? () => controller.nextSegment()
                          : null,
                      child: const Text('下一段'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('结束答辩？'),
                        content: const Text('将保存本次用时记录（用于后续报告页）。'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('取消'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text('结束'),
                          ),
                        ],
                      ),
                    );
                    if (ok != true) return;

                    final record = await controller.endSession();
                    if (!context.mounted) return;
                    if (record == null) {
                      Navigator.of(context).maybePop();
                      return;
                    }

                    context.push(
                      AppRoutes.report.replaceFirst(':recordId', record.id),
                    );
                  },
                  child: const Text('结束'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BigTimerCard extends StatelessWidget {
  const _BigTimerCard({
    required this.label,
    required this.value,
    required this.emphasis,
  });

  final String label;
  final String value;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final color = emphasis ? Theme.of(context).colorScheme.error : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (color ?? Theme.of(context).dividerColor).withValues(
            alpha: 0.6,
          ),
        ),
      ),
      child: Column(
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
