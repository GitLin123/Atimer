import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../domain/pro/pro_gate.dart';
import '../../domain/templates/built_in_templates.dart';
import '../../domain/templates/template_models.dart';
import '../controllers/plans_controller.dart';
import '../controllers/pro_controller.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(plansControllerProvider);

    final pro = ref.watch(proControllerProvider);
    final proGate = ProGate(isPro: pro.isPro);

    return Scaffold(
      appBar: AppBar(
        title: const Text('答辩计时器 Pro'),
        actions: [
          IconButton(
            tooltip: '设置',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '计划（${state.plans.length}）',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (state.plans.isEmpty)
            const Text('暂无计划。点击右下角创建一个。')
          else
            ...state.plans.map(
              (p) => Card(
                child: ListTile(
                  title: Text(p.name),
                  subtitle: Text(
                    '总目标：${p.totalTargetSec}s｜段落：${p.segments.length}',
                  ),
                  onTap: () {
                    ref.read(plansControllerProvider.notifier).selectPlan(p.id);
                    context.push(
                      AppRoutes.planEditor.replaceFirst(':planId', p.id),
                    );
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => ref
                        .read(plansControllerProvider.notifier)
                        .deletePlan(p.id),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          if (!pro.isPro)
            Card(
              child: ListTile(
                leading: const Icon(Icons.lock_open),
                title: const Text('解锁 Pro'),
                subtitle: const Text('无限计划 / 报告高清导出 / 更多提醒'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.pro),
              ),
            ),
          const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (!proGate.canCreateNewPlan(
            existingPlanCount: state.plans.length,
          )) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('免费版仅支持 1 个计划（Pro 可解锁无限计划）')),
            );
            return;
          }

          final template = await _pickTemplate(context);
          if (template == null) return;

          if (!context.mounted) return;
          final minutes = await _pickTotalMinutes(context);
          if (minutes == null) return;

          if (!context.mounted) return;
          final controller = ref.read(plansControllerProvider.notifier);
          try {
            final plan = await controller.createPlanFromTemplate(
              template: template,
              totalMinutes: minutes,
            );
            if (!context.mounted) return;
            context.push(AppRoutes.planEditor.replaceFirst(':planId', plan.id));
          } catch (_) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('创建计划失败，请重试')));
          }
        },
        label: const Text('新建计划'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Future<PlanTemplate?> _pickTemplate(BuildContext context) async {
    return showModalBottomSheet<PlanTemplate>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(
                title: Text('选择段落模板'),
                subtitle: Text('MVP：区分本科 / 研究生'),
              ),
              ...builtInPlanTemplates.map(
                (t) => ListTile(
                  title: Text(t.title),
                  subtitle: Text(
                    t.audience == AudienceType.undergraduate ? '本科' : '研究生',
                  ),
                  onTap: () => Navigator.of(context).pop(t),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<int?> _pickTotalMinutes(BuildContext context) async {
    return showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(
                title: Text('选择总时长'),
                subtitle: Text('内置：8/10/12/15 + 组会 20 分钟'),
              ),
              ...builtInTotalMinutes.map(
                (m) => ListTile(
                  title: Text('$m 分钟'),
                  onTap: () => Navigator.of(context).pop(m),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
