// Firestore heeft de Unity-herstelling bevestigd.
class ArResult {
  final String glitchId;
  final int durationSeconds;
  final bool newRepair;
  const ArResult({
    required this.glitchId,
    required this.durationSeconds,
    required this.newRepair,
  });
}
