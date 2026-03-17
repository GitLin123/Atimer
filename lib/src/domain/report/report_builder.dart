import '../../data/models/plan.dart';
import '../../data/models/session_record.dart';
import 'report_models.dart';

ReportSummary buildReportSummary({
  required Plan plan,
  required SessionRecord record,
}) {
  final actualById = <String, int>{
    for (final a in record.segmentActualSec) a.segmentId: a.actualSec,
  };

  final rows = <ReportRow>[];
  for (final s in plan.segments) {
    rows.add(
      ReportRow(
        segmentTitle: s.title,
        targetSec: s.targetSec,
        actualSec: actualById[s.id] ?? 0,
      ),
    );
  }

  return ReportSummary(
    totalTargetSec: plan.totalTargetSec,
    totalActualSec: record.totalActualSec,
    rows: rows,
  );
}
