import 'package:flutter/widgets.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/triage_record.dart';
import '../repositories/triage_repository.dart';
import 'mock_api_service.dart';

/// Drives all network sync. 


class SyncQueueService with WidgetsBindingObserver {
  final TriageRepository repository;
  final TriageApiService apiService;

  SyncQueueService({required this.repository, required this.apiService});

  bool _isProcessing = false; // guards against overlapping sync runs

  void start() {
    WidgetsBinding.instance.addObserver(this);
    Connectivity().onConnectivityChanged.listen((results) {
      final hasNetwork = results.any((r) => r != ConnectivityResult.none);
      if (hasNetwork) processPendingQueue();
    });
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {

    if (state == AppLifecycleState.resumed) {
      processPendingQueue();
    }
  }

  Future<void> submitAndSync(TriageRecord record) async {
    await _attemptUpload(record);
  }

  /// Sweeps every record still marked pending and retries each.

  Future<void> processPendingQueue() async {
    if (_isProcessing) return;
    _isProcessing = true;
    try {
      final pending = repository.getPending();
      for (final record in pending) {
        await _attemptUpload(record);
      }
    } finally {
      _isProcessing = false;
    }
  }

  Future<void> _attemptUpload(TriageRecord record) async {
    try {
      await apiService.submitTriage(record);
      await repository.markSynced(record.id);
    } catch (_) {
  
    }
  }
}
