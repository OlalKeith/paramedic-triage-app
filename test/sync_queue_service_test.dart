import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:paramedic_triage_app/models/triage_record.dart';
import 'package:paramedic_triage_app/repositories/triage_repository.dart';
import 'package:paramedic_triage_app/services/mock_api_service.dart';
import 'package:paramedic_triage_app/services/sync_queue_service.dart';

class FakeApiService implements TriageApiService {
  bool shouldFail;
  int callCount = 0;

  FakeApiService({this.shouldFail = false});

  @override
  Future<void> submitTriage(TriageRecord record) async {
    callCount++;
    if (shouldFail) {
      throw Exception('simulated network failure');
    }
  }
}

void main() {
  late Directory tempDir;
  late TriageRepository repository;
  late FakeApiService fakeApi;
  late SyncQueueService syncQueue;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_test_');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TriageRecordAdapter());
    }
    repository = TriageRepository();
    await repository.init();
    fakeApi = FakeApiService();
    syncQueue = SyncQueueService(repository: repository, apiService: fakeApi);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  TriageRecord buildRecord(String id) {
    return TriageRecord(
      id: id,
      patientName: 'Test Patient',
      conditionDescription: 'Test condition',
      priorityLevel: 2,
      status: PatientStatus.pending,
      createdAt: DateTime.now(),
    );
  }

  test('successful upload marks the record synced', () async {
    final record = buildRecord('r1');
    await repository.save(record);

    await syncQueue.submitAndSync(record);

    expect(repository.getPending(), isEmpty);
    expect(fakeApi.callCount, 1);
  });

  test(
    'failed upload leaves the record pending, no exception thrown',
    () async {
      fakeApi.shouldFail = true;
      final record = buildRecord('r2');
      await repository.save(record);

      // Should not throw - failures and left for retry.
      await syncQueue.submitAndSync(record);

      expect(repository.getPending().length, 1);
    },
  );

  test(
    'processPendingQueue retries a previously failed record and succeeds',
    () async {
      fakeApi.shouldFail = true;
      final record = buildRecord('r3');
      await repository.save(record);
      await syncQueue.submitAndSync(record); // fails, stays pending

      expect(repository.getPending().length, 1);

      fakeApi.shouldFail = false; // network "comes back"
      await syncQueue.processPendingQueue();

      expect(repository.getPending(), isEmpty);
      expect(fakeApi.callCount, 2); // first failed attempt + retry
    },
  );

  test(
    'processPendingQueue only touches pending records, not synced ones',
    () async {
      final synced = buildRecord('r4');
      await repository.save(synced);
      await repository.markSynced('r4');

      await syncQueue.processPendingQueue();

      expect(fakeApi.callCount, 0);
    },
  );
}
