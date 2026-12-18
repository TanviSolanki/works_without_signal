import 'package:flutter_test/flutter_test.dart';
import 'package:works_without_signal/visit.dart';
import 'package:works_without_signal/visit_controller.dart';
import 'package:works_without_signal/visit_service.dart';

class MemoryStore implements VisitStore {
  List<Visit> data = [];
  @override
  Future<List<Visit>> load() async => List.of(data);
  @override
  Future<void> save(List<Visit> visits) async {
    data = List.of(visits);
  }
}

void main() {
  test('a failed sync is saved and succeeds on retry after restart', () async {
    final store = MemoryStore();
    final first = VisitController(store: store, endpoint: FakeSyncEndpoint());
    await first.start(automaticRetry: false);
    await first.add('Corner Shop', Outcome.followUp, 'Visit next week');
    expect(store.data.single.synced, isFalse);
    expect(store.data.single.attempts, 1);
    first.dispose();

    final restarted =
        VisitController(store: store, endpoint: FakeSyncEndpoint());
    await restarted.start(automaticRetry: false);
    expect(restarted.today.single.synced, isTrue);
    expect(store.data.single.attempts, 2);
    restarted.dispose();
  });

  test('visit data survives JSON serialization', () {
    final visit = Visit(
        id: '1',
        shop: 'Market',
        outcome: Outcome.interested,
        note: 'Call Monday',
        createdAt: DateTime(2026, 1, 2),
        attempts: 1);
    final restored = decodeVisits(encodeVisits([visit])).single;
    expect(restored.toJson(), visit.toJson());
  });
}
