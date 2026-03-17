import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/duration_format.dart';
import '../../data/models/plan.dart';
import '../../data/models/teleprompter_anchor.dart';
import '../controllers/plans_controller.dart';

/// MVP Teleprompter:
/// - 讲稿编辑（文本）
/// - 自动滚动 + 速度/字号/行距
/// - 段落锚点：将当前滚动位置写入 anchors（charIndex）
class TeleprompterPage extends ConsumerStatefulWidget {
  const TeleprompterPage({super.key, required this.planId});

  final String planId;

  @override
  ConsumerState<TeleprompterPage> createState() => _TeleprompterPageState();
}

class _TeleprompterPageState extends ConsumerState<TeleprompterPage> {
  final _scroll = ScrollController();
  final _textCtrl = TextEditingController();

  Timer? _timer;
  bool _autoScroll = true;

  double _fontSize = 28;
  double _lineHeight = 1.4;

  /// px/s (will be scaled by dt)
  double _speed = 30;

  Plan? _plan;

  @override
  void initState() {
    super.initState();

    // 常亮（避免读稿时息屏）
    // ignore: discarded_futures
    () async {
      try {
        await WakelockPlus.enable();
      } catch (_) {}
    }();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final plans = ref.read(plansControllerProvider);
      final plan = plans.plans.where((p) => p.id == widget.planId).firstOrNull;
      if (!mounted) return;
      if (plan == null) {
        Navigator.of(context).maybePop();
        return;
      }

      setState(() {
        _plan = plan;
        _fontSize = plan.teleprompter.fontSize;
        _lineHeight = plan.teleprompter.lineHeight;
        _speed = (plan.teleprompter.scrollSpeed * 30).clamp(5, 200);
        _textCtrl.text = plan.teleprompter.text;
      });

      _startTimer();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    _textCtrl.dispose();

    // ignore: discarded_futures
    () async {
      try {
        await WakelockPlus.disable();
      } catch (_) {}
    }();

    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!_autoScroll) return;
      if (!_scroll.hasClients) return;

      final pos = _scroll.position;
      if (!pos.hasContentDimensions) return;

      final next = (pos.pixels + (_speed / 60.0)).clamp(
        0.0,
        pos.maxScrollExtent,
      );
      if (next == pos.pixels) return;
      _scroll.jumpTo(next);
    });
  }

  Future<void> _saveTeleprompter() async {
    final plan = _plan;
    if (plan == null) return;

    final updated = plan.copyWith(
      teleprompter: plan.teleprompter.copyWith(
        text: _textCtrl.text,
        fontSize: _fontSize,
        lineHeight: _lineHeight,
        scrollSpeed: (_speed / 30.0),
      ),
    );

    await ref.read(plansControllerProvider.notifier).updatePlan(updated);
    setState(() => _plan = updated);

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('已保存提词器设置')));
  }

  /// 当前滚动位置 -> 近似字符索引。
  /// MVP 采用线性映射（字符数 vs content height）。
  int _estimateCharIndex() {
    final text = _textCtrl.text;
    if (text.isEmpty) return 0;
    if (!_scroll.hasClients) return 0;

    final pos = _scroll.position;
    final max = pos.maxScrollExtent;
    if (max <= 0) return 0;

    final ratio = (pos.pixels / max).clamp(0.0, 1.0);
    return (ratio * text.length).round();
  }

  Future<void> _setAnchorForSegment() async {
    final plan = _plan;
    if (plan == null) return;

    if (plan.segments.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请先在计划里添加段落')));
      return;
    }

    final seg = await showModalBottomSheet<_SegPick>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(
                title: Text('选择段落锚点'),
                subtitle: Text('将当前滚动位置记录为该段落的起始位置'),
              ),
              ...plan.segments.map(
                (s) => ListTile(
                  title: Text(s.title),
                  subtitle: Text('目标 ${formatMmSs(s.targetSec)}'),
                  onTap: () => Navigator.of(
                    context,
                  ).pop(_SegPick(id: s.id, title: s.title)),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (seg == null) return;

    final idx = _estimateCharIndex();

    final anchors = [...plan.teleprompter.anchors]
      ..removeWhere((a) => a.segmentId == seg.id)
      ..add(TeleprompterAnchor(segmentId: seg.id, charIndex: idx));

    final updated = plan.copyWith(
      teleprompter: plan.teleprompter.copyWith(anchors: anchors),
    );

    await ref.read(plansControllerProvider.notifier).updatePlan(updated);
    setState(() => _plan = updated);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已设置锚点：${seg.title} → charIndex=$idx')),
    );
  }

  void _jumpToSegmentAnchor() {
    final plan = _plan;
    if (plan == null) return;

    if (!_scroll.hasClients) return;

    // MVP：跳到第一个锚点（后续可与答辩模式联动：跳到当前段落锚点）
    if (plan.teleprompter.anchors.isEmpty) return;

    final anchor = plan.teleprompter.anchors.first;
    final textLen = _textCtrl.text.length;
    if (textLen <= 0) return;

    final ratio = (anchor.charIndex / textLen).clamp(0.0, 1.0);
    final pos = _scroll.position;
    final target = ratio * pos.maxScrollExtent;

    _scroll.animateTo(
      target,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;

    if (plan == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final style = TextStyle(fontSize: _fontSize, height: _lineHeight);

    return Scaffold(
      appBar: AppBar(
        title: const Text('提词器'),
        actions: [
          IconButton(
            tooltip: _autoScroll ? '关闭自动滚动' : '开启自动滚动',
            icon: Icon(_autoScroll ? Icons.pause_circle : Icons.play_circle),
            onPressed: () => setState(() => _autoScroll = !_autoScroll),
          ),
          IconButton(
            tooltip: '跳到锚点',
            icon: const Icon(Icons.bookmark),
            onPressed: _jumpToSegmentAnchor,
          ),
          IconButton(
            tooltip: '保存',
            icon: const Icon(Icons.save_outlined),
            onPressed: _saveTeleprompter,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                controller: _textCtrl,
                maxLines: null,
                expands: true,
                style: style,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: '粘贴讲稿到这里…',
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text('字号'),
                      Expanded(
                        child: Slider(
                          value: _fontSize,
                          min: 18,
                          max: 48,
                          divisions: 30,
                          label: _fontSize.toStringAsFixed(0),
                          onChanged: (v) => setState(() => _fontSize = v),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text('行距'),
                      Expanded(
                        child: Slider(
                          value: _lineHeight,
                          min: 1.0,
                          max: 2.0,
                          divisions: 20,
                          label: _lineHeight.toStringAsFixed(1),
                          onChanged: (v) => setState(() => _lineHeight = v),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text('速度'),
                      Expanded(
                        child: Slider(
                          value: _speed,
                          min: 5,
                          max: 200,
                          divisions: 39,
                          label: '${_speed.toStringAsFixed(0)}px/s',
                          onChanged: (v) => setState(() => _speed = v),
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: _setAnchorForSegment,
                        child: const Text('设锚点'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegPick {
  const _SegPick({required this.id, required this.title});

  final String id;
  final String title;
}

extension _FirstOrNullExt<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (!it.moveNext()) return null;
    return it.current;
  }
}
