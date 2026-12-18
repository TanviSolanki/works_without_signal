import 'package:shared_preferences/shared_preferences.dart';
import '../models/visit.dart';

abstract class VisitStore {
  Future<List<Visit>> load();
  Future<void> save(List<Visit> visits);
}

class PhoneVisitStore implements VisitStore {
  static const _key = 'field_visits_v1';

  @override
  Future<List<Visit>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_key);
    return data == null ? [] : decodeVisits(data);
  }

  @override
  Future<void> save(List<Visit> visits) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(_key, encodeVisits(visits));
    if (!saved) throw StateError('Could not save visits on this device.');
  }
}

abstract class SyncEndpoint {
  Future<bool> send(Visit visit);
}

// Simulates a failed first request and a successful retry for each visit.
class FakeSyncEndpoint implements SyncEndpoint {
  @override
  Future<bool> send(Visit visit) async => visit.attempts >= 2;
}
