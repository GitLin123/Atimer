enum AudienceType { undergraduate, graduate }

class SegmentTemplate {
  const SegmentTemplate({required this.title, required this.weight});

  final String title;

  /// Relative weight (not seconds).
  final double weight;
}

class PlanTemplate {
  const PlanTemplate({
    required this.id,
    required this.title,
    required this.audience,
    required this.segments,
  });

  final String id;
  final String title;
  final AudienceType audience;
  final List<SegmentTemplate> segments;
}
