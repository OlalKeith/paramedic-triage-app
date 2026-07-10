import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:paramedic_triage_app/models/triage_record.dart';
import 'package:paramedic_triage_app/repositories/triage_repository.dart';

void main() {
  late Directory tempDir;
  late TriageRepository repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TriageRecordAdapter());
    }
    repository = TriageRepository();
    await repository.init();
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  TriageRecord buildRecord({SyncState state = SyncState.pending}) {
    return TriageRecord(
      id: 'id-1',
      patientName: 'Jane Doe',
      conditionDescription: 'Chest pain',
      priorityLevel: 1,
      status: PatientStatus.pending,
      createdAt: DateTime.now(),
      syncState: state,
    );
  }

  test('save persists a record and getAll returns it', () async {
    final record = buildRecord();
    await repository.save(record);

    final all = repository.getAll();
    expect(all.length, 1);
    expect(all.first.patientName, 'Jane Doe');
  });

  test('getPending only returns records still marked pending', () async {
    await repository.save(buildRecord());
    await repository.save(
      TriageRecord(
        id: 'id-2',
        patientName: 'John Smith',
        conditionDescription: 'Fracture',
        priorityLevel: 3,
        status: PatientStatus.inTransit,
        createdAt: DateTime.now(),
        syncState: SyncState.synced,
      ),
    );

    final pending = repository.getPending();
    expect(pending.length, 1);
    expect(pending.first.id, 'id-1');
  });

  test('markSynced flips a record from pending to synced', () async {
    await repository.save(buildRecord());
    await repository.markSynced('id-1');

    final pending = repository.getPending();
    expect(pending, isEmpty);
  });
}
