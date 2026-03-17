class ReportRow {
  const ReportRow({
    required this.segmentTitle,
    required this.targetSec,
    required this.actualSec,
  });

  final String segmentTitle;
  final int targetSec;
  final int actualSec;

  int get diffSec => actualSec - targetSec;
  bool get isOvertime => diffSec > 0;
}

class ReportSummary {
  const ReportSummary({
    required this.totalTargetSec,
    required this.totalActualSec,
    required this.rows,
  });

  final int totalTargetSec;
  final int totalActualSec;
  final List<ReportRow> rows;

  int get totalDiffSec => totalActualSec - totalTargetSec;
  int get overtimeSegmentCount => rows.where((r) => r.diffSec > 0).length;
  int get undertimeSegmentCount => rows.where((r) => r.diffSec < 0).length;
}
