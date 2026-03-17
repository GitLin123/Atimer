import 'package:flutter_test/flutter_test.dart';

import 'package:defense_timer/src/core/duration_format.dart';

void main() {
  testWidgets('Duration format smoke test', (tester) async {
    await tester.pump();

    expect(formatMmSs(0), '00:00');
    expect(formatMmSs(60), '01:00');
    expect(formatMmSs(3600), '60:00');
    expect(formatMmSs(-30), '00:00');
  });
}
