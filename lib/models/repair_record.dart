class RepairRecord {
  final String glitchId;
  final DateTime repairedAt;
  final int durationSeconds;

  const RepairRecord({
    required this.glitchId,
    required this.repairedAt,
    required this.durationSeconds,
  });

  factory RepairRecord.fromLegacyMap(Map<String, dynamic> map) => RepairRecord(
    glitchId: map['glitch_id'] as String,
    repairedAt: DateTime.parse(map['repaired_at'] as String),
    durationSeconds: map['duration_seconds'] as int,
  );
}
