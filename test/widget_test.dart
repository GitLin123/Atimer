import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:defense_timer/main.dart';
import 'package:defense_timer/src/data/models/plan.dart';
import 'package:defense_timer/src/data/repositories/plans_repository.dart';

class _FakePlansRepository extends PlansRepository {
  _FakePlansRepository();

  final Map<String, Plan> _store = <String, Plan>{};

  @override
  List<Plan> listAll() => _store.values.toList(growable: false);

  @override
  Future<void> upsert(Plan plan) async {
    _store[plan.id] = plan;
  }

  @override
  Future<void> deleteById(String id) async {
    _store.remove(id);
  }

  @override
  Plan? getById(String id) => _store[id];
}

void main() {
  testWidgets('App boot smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          plansRepositoryProvider.overrideWithValue(_FakePlansRepository()),
        ],
        child: const DefenseTimerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('答辩计时器 Pro'), findsOneWidget);
    expect(find.textContaining('计划（'), findsOneWidget);
  });
}
