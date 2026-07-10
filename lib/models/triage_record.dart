import 'package:hive/hive.dart';

/// Domain status the paramedic sets on the form itself.
enum PatientStatus { pending, inTransit }

/// Internal sync bookkeeping.
/// purely tracks whether this record has reached the server.
enum SyncState { pending, synced }

/// A single triage intake record.

class TriageRecord extends HiveObject {
  final String id; // local uuid, generated at creation time
  final String patientName;
  final String conditionDescription;
  final int priorityLevel; // 1 (most critical) to 5 (least)
  final PatientStatus status;
  final DateTime createdAt;
  SyncState syncState; // mutable: flips pending -> synced after upload

  TriageRecord({
    required this.id,
    required this.patientName,
    required this.conditionDescription,
    required this.priorityLevel,
    required this.status,
    required this.createdAt,
    this.syncState = SyncState.pending,
  });
}


class TriageRecordAdapter extends TypeAdapter<TriageRecord> {
  @override
  final int typeId = 0;

  @override
  TriageRecord read(BinaryReader reader) {
    return TriageRecord(
      id: reader.readString(),
      patientName: reader.readString(),
      conditionDescription: reader.readString(),
      priorityLevel: reader.readInt(),
      status: PatientStatus.values[reader.readInt()],
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      syncState: SyncState.values[reader.readInt()],
    );
  }

  @override
  void write(BinaryWriter writer, TriageRecord obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.patientName);
    writer.writeString(obj.conditionDescription);
    writer.writeInt(obj.priorityLevel);
    writer.writeInt(obj.status.index);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.syncState.index);
  }
}
