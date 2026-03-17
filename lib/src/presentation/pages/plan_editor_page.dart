import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/duration_format.dart';
import '../../core/ids.dart';
import '../../data/models/plan.dart';
import '../../data/models/segment.dart';
import '../../domain/plans/plan_validation.dart';
import '../../domain/plans/segment_distribution.dart';
import '../controllers/plans_controller.dart';

class PlanEditorPage extends ConsumerStatefulWidget {
  const PlanEditorPage({super.key, required this.planId});

  final String planId;

  @override
  ConsumerState<PlanEditorPage> createState() => _PlanEditorPageState();
}

class _PlanEditorPageState extends ConsumerState<PlanEditorPage> {
  Plan? _original;
  Plan? _draft;

  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // 延迟到首帧后再读取 repository（避免 initState 中 watch/read 限制带来的混乱）。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(plansControllerProvider);
      final plan = state.plans.where((p) => p.id == widget.planId).firstOrNull;
      if (!mounted) return;

      if (plan == null) {
        // 兜底：回到上一页。
        Navigator.of(context).maybePop();
        return;
      }

      setState(() {
        _original = plan;
        _draft = plan;
        _nameController.text = plan.name;
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _isDirty {
    final o = _original;
    final d = _draft;
    if (o == null || d == null) return false;
    return o.name != d.name ||
        o.totalTargetSec != d.totalTargetSec ||
        o.qaTargetSec != d.qaTargetSec ||
        o.segments.length != d.segments.length ||
        !_listEqualsSegments(o.segments, d.segments);
  }

  bool _listEqualsSegments(List<Segment> a, List<Segment> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      final x = a[i];
      final y = b[i];
      if (x.id != y.id ||
          x.title != y.title ||
          x.targetSec != y.targetSec ||
          x.note != y.note) {
        return false;
      }
    }
    return true;
  }

  void _setDraft(Plan newDraft) {
    setState(() {
      _draft = newDraft;
    });
  }

  Future<void> _save() async {
    final d = _draft;
    if (d == null) return;

    final controller = ref.read(plansControllerProvider.notifier);
    await controller.updatePlan(d);

    if (!mounted) return;
    setState(() {
      _original = d;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('已保存')));
  }

  Future<void> _addSegment() async {
    final d = _draft;
    if (d == null) return;

    final result = await showDialog<_SegmentEditResult>(
      context: context,
      builder: (context) =>
          _SegmentEditDialog(title: '新段落', initialTitle: '新段落', initialSec: 60),
    );
    if (result == null) return;

    final seg = Segment(
      id: Ids.v4(),
      title: result.title,
      targetSec: result.targetSec,
    );

    _setDraft(d.copyWith(segments: [...d.segments, seg]));
  }

  Future<void> _editSegment(int index) async {
    final d = _draft;
    if (d == null) return;
    if (index < 0 || index >= d.segments.length) return;

    final seg = d.segments[index];

    final result = await showDialog<_SegmentEditResult>(
      context: context,
      builder: (context) => _SegmentEditDialog(
        title: '编辑段落',
        initialTitle: seg.title,
        initialSec: seg.targetSec,
      ),
    );
    if (result == null) return;

    final newSeg = seg.copyWith(
      title: result.title,
      targetSec: result.targetSec,
    );
    final next = [...d.segments];
    next[index] = newSeg;

    _setDraft(d.copyWith(segments: next));
  }

  void _deleteSegment(int index) {
    final d = _draft;
    if (d == null) return;
    if (index < 0 || index >= d.segments.length) return;

    final next = [...d.segments]..removeAt(index);
    _setDraft(d.copyWith(segments: next));
  }

  void _reorder(int oldIndex, int newIndex) {
    final d = _draft;
    if (d == null) return;

    final next = [...d.segments];
    if (newIndex > oldIndex) newIndex -= 1;

    final item = next.removeAt(oldIndex);
    next.insert(newIndex, item);

    _setDraft(d.copyWith(segments: next));
  }

  void _applyEvenly() {
    final d = _draft;
    if (d == null) return;

    final nextSegments = distributeEvenly(
      segments: d.segments,
      totalSec: d.totalTargetSec,
    );

    _setDraft(d.copyWith(segments: nextSegments));
  }

  void _applyProportionally() {
    final d = _draft;
    if (d == null) return;

    final nextSegments = distributeProportionally(
      segments: d.segments,
      totalSec: d.totalTargetSec,
    );

    _setDraft(d.copyWith(segments: nextSegments));
  }

  Future<void> _editTotalTarget() async {
    final d = _draft;
    if (d == null) return;

    final initial = d.totalTargetSec;

    final result = await showDialog<int>(
      context: context,
      builder: (context) =>
          _DurationPickDialog(title: '设置总时长', initialSec: initial),
    );
    if (result == null) return;

    _setDraft(d.copyWith(totalTargetSec: result));
  }

  @override
  Widget build(BuildContext context) {
    final d = _draft;

    if (d == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final validation = validatePlanTargets(d);

    return Scaffold(
      appBar: AppBar(
        title: const Text('计划编辑'),
        actions: [
          IconButton(
            tooltip: '提词器',
            icon: const Icon(Icons.speaker_notes_outlined),
            onPressed: () {
              context.push(
                AppRoutes.teleprompter.replaceFirst(':planId', d.id),
              );
            },
          ),
          IconButton(
            tooltip: '开始答辩',
            icon: const Icon(Icons.play_arrow),
            onPressed: () {
              context.push(AppRoutes.defenseMode.replaceFirst(':planId', d.id));
            },
          ),
          TextButton(
            onPressed: _isDirty ? _save : null,
            child: const Text('保存'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: '计划名',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) {
              _setDraft(d.copyWith(name: v));
            },
          ),
          const SizedBox(height: 12),

          Card(
            child: ListTile(
              title: const Text('总时长'),
              subtitle: Text('${formatMmSs(d.totalTargetSec)}（mm:ss）'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _editTotalTarget,
            ),
          ),

          const SizedBox(height: 12),
          if (validation.isMismatch)
            _MismatchBanner(
              diffSec: validation.diffSec,
              onEven: _applyEvenly,
              onProportional: _applyProportionally,
              sumSegmentsSec: validation.sumSegmentsSec,
              totalTargetSec: validation.totalTargetSec,
            ),

          Row(
            children: [
              Text(
                '段落（${d.segments.length}）',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Spacer(),
              IconButton(
                onPressed: _addSegment,
                icon: const Icon(Icons.add_circle_outline),
                tooltip: '添加段落',
              ),
            ],
          ),
          const SizedBox(height: 8),

          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: d.segments.length,
            onReorder: _reorder,
            itemBuilder: (context, index) {
              final s = d.segments[index];
              return Card(
                key: ValueKey(s.id),
                child: ListTile(
                  title: Text(s.title),
                  subtitle: Text('目标：${formatMmSs(s.targetSec)}'),
                  leading: const Icon(Icons.drag_handle),
                  onTap: () => _editSegment(index),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteSegment(index),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 24),
          const Text('提示：总时长与段落之和允许不一致（会提示偏差）；也可使用“一键平均/按比例分配”快速对齐。'),
        ],
      ),
    );
  }
}

class _MismatchBanner extends StatelessWidget {
  const _MismatchBanner({
    required this.diffSec,
    required this.sumSegmentsSec,
    required this.totalTargetSec,
    required this.onEven,
    required this.onProportional,
  });

  final int diffSec;
  final int sumSegmentsSec;
  final int totalTargetSec;
  final VoidCallback onEven;
  final VoidCallback onProportional;

  @override
  Widget build(BuildContext context) {
    final isOver = diffSec > 0;
    final text = isOver
        ? '段落之和比总时长多 ${formatMmSs(diffSec)}'
        : '段落之和比总时长少 ${formatMmSs(-diffSec)}';

    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('时长不一致', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(text),
            const SizedBox(height: 6),
            Text(
              '段落之和：${formatMmSs(sumSegmentsSec)}｜总时长：${formatMmSs(totalTargetSec)}',
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(onPressed: onEven, child: const Text('一键平均')),
                OutlinedButton(
                  onPressed: onProportional,
                  child: const Text('按比例分配'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentEditResult {
  const _SegmentEditResult({required this.title, required this.targetSec});

  final String title;
  final int targetSec;
}

class _SegmentEditDialog extends StatefulWidget {
  const _SegmentEditDialog({
    required this.title,
    required this.initialTitle,
    required this.initialSec,
  });

  final String title;
  final String initialTitle;
  final int initialSec;

  @override
  State<_SegmentEditDialog> createState() => _SegmentEditDialogState();
}

class _SegmentEditDialogState extends State<_SegmentEditDialog> {
  late final TextEditingController _title;
  late int _minutes;
  late int _seconds;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.initialTitle);

    final sec = widget.initialSec < 0 ? 0 : widget.initialSec;
    _minutes = sec ~/ 60;
    _seconds = sec % 60;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  int get _targetSec => (_minutes * 60) + _seconds;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _title,
            decoration: const InputDecoration(
              labelText: '段落名',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: '分钟',
                    border: OutlineInputBorder(),
                  ),
                  controller: TextEditingController(text: '$_minutes'),
                  onChanged: (v) {
                    final m = int.tryParse(v) ?? 0;
                    setState(() => _minutes = m < 0 ? 0 : m);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: '秒',
                    border: OutlineInputBorder(),
                  ),
                  controller: TextEditingController(text: '$_seconds'),
                  onChanged: (v) {
                    final s = int.tryParse(v) ?? 0;
                    setState(() => _seconds = s.clamp(0, 59));
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final title = _title.text.trim();
            if (title.isEmpty) return;
            Navigator.of(
              context,
            ).pop(_SegmentEditResult(title: title, targetSec: _targetSec));
          },
          child: const Text('确定'),
        ),
      ],
    );
  }
}

class _DurationPickDialog extends StatefulWidget {
  const _DurationPickDialog({required this.title, required this.initialSec});

  final String title;
  final int initialSec;

  @override
  State<_DurationPickDialog> createState() => _DurationPickDialogState();
}

class _DurationPickDialogState extends State<_DurationPickDialog> {
  late int _minutes;
  late int _seconds;

  @override
  void initState() {
    super.initState();
    final sec = widget.initialSec < 0 ? 0 : widget.initialSec;
    _minutes = sec ~/ 60;
    _seconds = sec % 60;
  }

  int get _value => (_minutes * 60) + _seconds;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Row(
        children: [
          Expanded(
            child: TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '分钟',
                border: OutlineInputBorder(),
              ),
              controller: TextEditingController(text: '$_minutes'),
              onChanged: (v) {
                final m = int.tryParse(v) ?? 0;
                setState(() => _minutes = m < 0 ? 0 : m);
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '秒',
                border: OutlineInputBorder(),
              ),
              controller: TextEditingController(text: '$_seconds'),
              onChanged: (v) {
                final s = int.tryParse(v) ?? 0;
                setState(() => _seconds = s.clamp(0, 59));
              },
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_value),
          child: const Text('确定'),
        ),
      ],
    );
  }
}

extension _FirstOrNullExt<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (!it.moveNext()) return null;
    return it.current;
  }
}
