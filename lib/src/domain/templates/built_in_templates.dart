import 'template_models.dart';

/// 内置总时长模板（分钟）
/// PRD 确认：8/10/12/15 + 组会 20
const builtInTotalMinutes = <int>[8, 10, 12, 15, 20];

/// 段落模板（本科/研究生）
/// 说明：MVP 先给出“可用且常见”的结构；后续可在设置页开放自定义模板。
final builtInPlanTemplates = <PlanTemplate>[
  const PlanTemplate(
    id: 'ug_defense',
    title: '本科｜毕设答辩',
    audience: AudienceType.undergraduate,
    segments: [
      SegmentTemplate(title: '研究背景', weight: 1.0),
      SegmentTemplate(title: '方案与实现', weight: 3.0),
      SegmentTemplate(title: '实验与结果', weight: 3.0),
      SegmentTemplate(title: '总结与展望', weight: 1.5),
    ],
  ),
  const PlanTemplate(
    id: 'grad_defense',
    title: '研究生｜开题/中期/毕业答辩',
    audience: AudienceType.graduate,
    segments: [
      SegmentTemplate(title: '研究背景与问题', weight: 1.2),
      SegmentTemplate(title: '相关工作', weight: 1.0),
      SegmentTemplate(title: '方法与创新点', weight: 3.2),
      SegmentTemplate(title: '实验设计与结果', weight: 3.0),
      SegmentTemplate(title: '总结与展望', weight: 1.6),
    ],
  ),
];
