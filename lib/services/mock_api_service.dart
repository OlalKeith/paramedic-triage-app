import 'dart:math';
import '../models/triage_record.dart';

/// Interface the sync queue depends on.

abstract class TriageApiService {
  Future<void> submitTriage(TriageRecord record);
}

/// Stands in for POST /api/v1/triage. 
class MockApiService implements TriageApiService {
  final Random _random = Random();


  double failureRate;

  MockApiService({this.failureRate = 0.3});

  /// Simulates uploading one record. 
  @override
  Future<void> submitTriage(TriageRecord record) async {
    await Future.delayed(const Duration(seconds: 2));

    if (_random.nextDouble() < failureRate) {
      throw Exception('Network error: could not reach /api/v1/triage');
    }
   
  }
}
