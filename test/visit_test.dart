import 'package:flutter_test/flutter_test.dart';
import 'package:works_without_signal/models/visit.dart';
import 'package:works_without_signal/view_models/visit_view_model.dart';
import 'package:works_without_signal/services/visit_service.dart';

class MemoryStore implements VisitStore {
  List<Visit> data = [];
  @override
  Future<List<Visit>> load() async => List.of(data);
  @override
  Future<void> save(List<Visit> visits) async {
    data = List.of(visits);
  }
}

class ScriptedSyncEndpoint implements SyncEndpoint {
  int calls = 0;

  @override
  Future<bool> send(Visit visit) async {
    calls++;
    if (calls == 1) return false;
    if (calls == 2) throw StateError('Network unavailable');
    return true;
  }
}

void main() {
  test('manual retry keeps failed visits pending until sync succeeds',
      () async {
    final store = MemoryStore();
    final endpoint = ScriptedSyncEndpoint();
    final viewModel = VisitViewModel(store: store, endpoint: endpoint);
    await viewModel.start(automaticRetry: false);

    await viewModel.add('Corner Shop', Outcome.followUp, 'Call Friday');
    final id = store.data.single.id;
    expect(store.data.single.synced, isFalse);
    expect(store.data.single.attempts, 1);

    // A network exception leaves the visit pending.
    await viewModel.retry(id);
    expect(store.data.single.synced, isFalse);
    expect(store.data.single.attempts, 2);

    await viewModel.retry(id);
    expect(store.data.single.synced, isTrue);
    expect(store.data.single.attempts, 3);

    // Already synced visits should not be sent again.
    await viewModel.retry(id);
    expect(endpoint.calls, 3);
    viewModel.dispose();
  });

  test('a failed sync is saved and succeeds on retry after restart', () async {
    final store = MemoryStore();
    final first = VisitViewModel(store: store, endpoint: FakeSyncEndpoint());
    await first.start(automaticRetry: false);
    await first.add('Corner Shop', Outcome.followUp, 'Visit next week');
    expect(store.data.single.synced, isFalse);
    expect(store.data.single.attempts, 1);
    first.dispose();

    final restarted =
        VisitViewModel(store: store, endpoint: FakeSyncEndpoint());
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
