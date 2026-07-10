import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart'; // StateNotifierProvider moved here in riverpod 3.x
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/triage_record.dart';
import '../repositories/triage_repository.dart';
import '../services/mock_api_service.dart';
import '../services/sync_queue_service.dart';

// Overridden in main() once the box is open.
final triageRepositoryProvider = Provider<TriageRepository>((ref) {
  throw UnimplementedError('overridden in main() after repository.init()');
});

final mockApiServiceProvider = Provider<MockApiService>((ref) {
  return MockApiService();
});

final syncQueueServiceProvider = Provider<SyncQueueService>((ref) {
  final service = SyncQueueService(
    repository: ref.watch(triageRepositoryProvider),
    apiService: ref.watch(mockApiServiceProvider),
  );
  service.start();
  ref.onDispose(service.dispose);
  return service;
});

// UI watches this, not Hive directly.
final triageRecordsProvider = StateNotifierProvider<TriageRecordsNotifier, List<TriageRecord>>(
  (ref) {
    final repository = ref.watch(triageRepositoryProvider);
    final syncQueue = ref.watch(syncQueueServiceProvider);
    return TriageRecordsNotifier(repository: repository, syncQueue: syncQueue);
  },
);

class TriageRecordsNotifier extends StateNotifier<List<TriageRecord>> {
  final TriageRepository repository;
  final SyncQueueService syncQueue;

  TriageRecordsNotifier({required this.repository, required this.syncQueue})
      : super(repository.getAll()) {
    repository.listenable().addListener(_refresh);
  }

  void _refresh() {
    state = repository.getAll();
  }

  // Save always happens. Sync is best-effort after.
  Future<void> submit(TriageRecord record) async {
    await repository.save(record);
    _refresh();
    await syncQueue.submitAndSync(record);
  }

  @override
  void dispose() {
    repository.listenable().removeListener(_refresh);
    super.dispose();
  }
}

// Feeds the sync status bar on the form screen.
final pendingCountProvider = Provider<int>((ref) {
  final records = ref.watch(triageRecordsProvider);
  return records.where((r) => r.syncState == SyncState.pending).length;
});

// Raw device connectivity, for the offline indicator only.
final isOfflineProvider = StreamProvider<bool>((ref) {
  return Connectivity().onConnectivityChanged.map(
        (results) => results.every((r) => r == ConnectivityResult.none),
      );
});