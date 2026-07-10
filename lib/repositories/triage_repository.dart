import 'package:flutter/foundation.dart'; // Listenable
import 'package:hive_flutter/hive_flutter.dart'; // adds .listenable() to Box
import '../models/triage_record.dart';


class TriageRepository {
  static const String boxName = 'triage_records';

  late Box<TriageRecord> _box;

  Future<void> init() async {
    _box = await Hive.openBox<TriageRecord>(boxName);
  }

  /// Save a new record locally. Called unconditionally on submit,
  /// before any network attempt - offline-first guarantee.
  Future<void> save(TriageRecord record) async {
    await _box.put(record.id, record);
  }

  /// All records, newest first. Used to render the form screen's list.
  List<TriageRecord> getAll() {
    final records = _box.values.toList();
    records.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return records;
  }

  /// Records still waiting to reach the server.
  List<TriageRecord> getPending() {
    return _box.values.where((r) => r.syncState == SyncState.pending).toList();
  }

  /// Flip a record to synced once the mock API confirms receipt.
  Future<void> markSynced(String id) async {
    final record = _box.get(id);
    if (record == null) return;
    record.syncState = SyncState.synced;
    await record.save(); 
  }

  /// Exposed for widgets that want to rebuild whenever the box changes,
  /// e.g. ValueListenableBuilder(valueListenable: repository.listenable()).
  Listenable listenable() => _box.listenable();
}
