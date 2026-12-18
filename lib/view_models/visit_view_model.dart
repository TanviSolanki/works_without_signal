import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/visit.dart';
import '../services/visit_service.dart';

class VisitViewModel extends ChangeNotifier {
  VisitViewModel({required this.store, required this.endpoint});

  final VisitStore store;
  final SyncEndpoint endpoint;
  List<Visit> _visits = [];
  List<Visit> get visits => List.unmodifiable(_visits);
  int get pendingCount => _visits.where((visit) => !visit.synced).length;

  bool ready = false;
  String? error;
  Timer? _timer;
  Future<void> _queue = Future.value();
  bool _disposed = false;

  List<Visit> get today {
    final now = DateTime.now();
    return _visits.where((v) {
      final date = v.createdAt.toLocal();
      return date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // Serialize writes and sync attempts so a retry cannot overwrite a new visit.
  Future<void> _run(Future<void> Function() operation) {
    final result = _queue.then((_) => operation());
    _queue = result.catchError((Object e) {
      error = 'Could not save changes. Please try again.';
      _notify();
    });
    return result;
  }

  Future<void> start({bool automaticRetry = true}) async {
    try {
      await _run(() async {
        _visits = await store.load();
        ready = true;
        error = null;
        _notify();
        await _syncAll();
      });
    } catch (_) {
      error = 'Could not load saved visits. Restart the app to try again.';
      _notify();
    }
    if (automaticRetry && !_disposed) {
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 15), (_) {
        retry().catchError((Object _) {});
      });
    }
  }

  Future<void> add(String shop, Outcome outcome, String note) => _run(() async {
        if (!ready || shop.trim().isEmpty) {
          throw ArgumentError('Shop name is required.');
        }
        final now = DateTime.now();
        final visit = Visit(
            id: now.microsecondsSinceEpoch.toString(),
            shop: shop.trim(),
            outcome: outcome,
            note: note.trim(),
            createdAt: now);
        final updated = [visit, ..._visits];
        await store.save(updated);
        _visits = updated;
        error = null;
        _notify();
        await _syncOne(visit.id);
      });

  Future<void> retry([String? id]) => _run(() async {
        if (!ready) return;
        if (id == null) {
          await _syncAll();
        } else {
          await _syncOne(id);
        }
      });

  Future<void> _syncAll() async {
    for (final visit in List<Visit>.of(_visits)) {
      if (!visit.synced) await _syncOne(visit.id);
    }
  }

  Future<void> _syncOne(String id) async {
    final index = _visits.indexWhere((v) => v.id == id);
    if (index < 0 || _visits[index].synced) return;
    final attempt =
        _visits[index].copyWith(attempts: _visits[index].attempts + 1);
    final updated = List<Visit>.of(_visits)..[index] = attempt;
    await store.save(updated);
    _visits = updated;
    _notify();
    bool success;
    try {
      success = await endpoint.send(attempt);
    } catch (_) {
      success = false;
    }
    if (success) {
      final synced = List<Visit>.of(_visits)
        ..[index] = attempt.copyWith(synced: true);
      await store.save(synced);
      _visits = synced;
      error = null;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
