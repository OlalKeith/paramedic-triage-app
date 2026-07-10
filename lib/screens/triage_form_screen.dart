import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/triage_record.dart';
import '../providers/triage_providers.dart';
import '../widgets/priority_selector.dart';
import '../widgets/sync_status_bar.dart';

class TriageFormScreen extends ConsumerStatefulWidget {
  const TriageFormScreen({super.key});

  @override
  ConsumerState<TriageFormScreen> createState() => _TriageFormScreenState();
}

class _TriageFormScreenState extends ConsumerState<TriageFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _conditionController = TextEditingController();

  int? _priority;
  PatientStatus _status = PatientStatus.pending;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _conditionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formValid = _formKey.currentState!.validate();
    if (!formValid || _priority == null) {
      if (_priority == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select a priority level before submitting')),
        );
      }
      return;
    }

    setState(() => _submitting = true);

    final record = TriageRecord(
      id: const Uuid().v4(),
      patientName: _nameController.text.trim(),
      conditionDescription: _conditionController.text.trim(),
      priorityLevel: _priority!,
      status: _status,
      createdAt: DateTime.now(),
    );

    // This call returns as soon as the local save completes - the
    // network attempt inside it runs but never blocks this UI thread
    // from moving on. That's what "does not fail or freeze" means here.
    await ref.read(triageRecordsProvider.notifier).submit(record);

    if (!mounted) return;
    setState(() => _submitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved locally. Syncing when connection allows.')),
    );

    _formKey.currentState!.reset();
    _nameController.clear();
    _conditionController.clear();
    setState(() {
      _priority = null;
      _status = PatientStatus.pending;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = ref.watch(pendingCountProvider);
    // asyncValue.value defaults to false (assume online) until the first
    // connectivity event arrives - avoids a false "offline" flash on launch.
    final isOffline = ref.watch(isOfflineProvider).value ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Triage Intake')),
      body: Column(
        children: [
          SyncStatusBar(pendingCount: pendingCount, isOffline: isOffline),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Patient name',
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _conditionController,
                      decoration: const InputDecoration(
                        labelText: 'Condition description',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 20),
                    const Text('Priority level', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    PrioritySelector(
                      selected: _priority,
                      onSelect: (level) => setState(() => _priority = level),
                    ),
                    const SizedBox(height: 20),
                    const Text('Status', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    SegmentedButton<PatientStatus>(
                      segments: const [
                        ButtonSegment(value: PatientStatus.pending, label: Text('Pending')),
                        ButtonSegment(value: PatientStatus.inTransit, label: Text('In-Transit')),
                      ],
                      selected: {_status},
                      onSelectionChanged: (s) => setState(() => _status = s.first),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _submitting ? null : _submit,
                        style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
                        child: _submitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Submit', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}