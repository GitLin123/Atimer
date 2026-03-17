import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/duration_format.dart';
import '../../data/models/plan.dart';
import '../../data/models/session_record.dart';
import '../../data/repositories/plans_repository.dart';
import '../../data/repositories/session_records_repository.dart';
import '../../domain/pro/pro_gate.dart';
import '../../domain/report/report_builder.dart';
import '../../domain/report/report_models.dart';
import '../controllers/pro_controller.dart';

class ReportPage extends ConsumerWidget {
  ReportPage({super.key, required this.recordId});

  final String recordId;

  final ScreenshotController _screenshotController = ScreenshotController();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.read(sessionRecordsRepositoryProvider).getById(recordId);
    if (record == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('用时报告')),
        body: const Center(child: Text('报告不存在或已被删除')),
      );
    }

    final plan = ref.read(plansRepositoryProvider).getById(record.planId);
    if (plan == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('用时报告')),
        body: const Center(child: Text('对应计划不存在或已被删除')),
      );
    }

    final summary = buildReportSummary(plan: plan, record: record);

    return Scaffold(
      appBar: AppBar(
        title: const Text('用时报告'),
        actions: [
          IconButton(
            tooltip: '导出/分享图片',
            icon: const Icon(Icons.ios_share),
            onPressed: () async {
              final isPro = ref.read(proControllerProvider).isPro;
              final gate = ProGate(isPro: isPro);
              if (!gate.canExportHdReport()) {
                // 免费版：暂时不做水印/低分辨率，直接提示升级
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('免费版不支持高清导出（Pro 可解锁）')),
                );
                return;
              }

              await _exportAndShare(context, summary, plan, record);
            },
          ),
        ],
      ),
      body: Screenshot(
        controller: _screenshotController,
        child: _ReportBody(summary: summary, plan: plan, record: record),
      ),
    );
  }

  Future<void> _exportAndShare(
    BuildContext context,
    ReportSummary summary,
    Plan plan,
    SessionRecord record,
  ) async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      final bytes = await _screenshotController.capture(pixelRatio: 3.0);
      if (bytes == null) {
        messenger.showSnackBar(const SnackBar(content: Text('导出失败')));
        return;
      }

      final fileName = 'report_${plan.id}_${record.id}.png';
      final xfile = XFile.fromData(
        bytes,
        name: fileName,
        mimeType: 'image/png',
      );

      await SharePlus.instance.share(
        ShareParams(
          files: [xfile],
          text: '答辩计时器 Pro｜用时报告\n总用时：${formatMmSs(summary.totalActualSec)}',
        ),
      );
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('导出失败')));
    }
  }
}

class _ReportBody extends StatelessWidget {
  const _ReportBody({
    required this.summary,
    required this.plan,
    required this.record,
  });

  final ReportSummary summary;
  final Plan plan;
  final SessionRecord record;

  @override
  Widget build(BuildContext context) {
    final totalDiff = summary.totalDiffSec;
    final diffText = totalDiff > 0
        ? '超时 ${formatMmSs(totalDiff)}'
        : totalDiff < 0
        ? '提前 ${formatMmSs(-totalDiff)}'
        : '刚好按时';

    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(plan.name, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _kv('总目标', formatMmSs(summary.totalTargetSec)),
                  _kv('总用时', formatMmSs(summary.totalActualSec)),
                  _kv('结论', diffText),
                  const SizedBox(height: 8),
                  Text(
                    '超时段落：${summary.overtimeSegmentCount}｜提前段落：${summary.undertimeSegmentCount}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('各段用时', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          _ReportTable(rows: summary.rows),
          const SizedBox(height: 12),
          Text(
            '生成时间：${DateTime.fromMillisecondsSinceEpoch(record.endedAtSec * 1000)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(width: 70, child: Text(k)),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ReportTable extends StatelessWidget {
  const _ReportTable({required this.rows});

  final List<ReportRow> rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: const [
                Expanded(
                  flex: 4,
                  child: Text(
                    '段落',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '目标',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '实际',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '差值',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const Divider(),
            ...rows.map((r) {
              final diff = r.diffSec;
              final diffLabel = diff > 0
                  ? '+${formatMmSs(diff)}'
                  : diff < 0
                  ? '-${formatMmSs(-diff)}'
                  : '00:00';
              final color = diff > 0
                  ? Theme.of(context).colorScheme.error
                  : diff < 0
                  ? Colors.blue
                  : null;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(flex: 4, child: Text(r.segmentTitle)),
                    Expanded(flex: 2, child: Text(formatMmSs(r.targetSec))),
                    Expanded(flex: 2, child: Text(formatMmSs(r.actualSec))),
                    Expanded(
                      flex: 2,
                      child: Text(
                        diffLabel,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
