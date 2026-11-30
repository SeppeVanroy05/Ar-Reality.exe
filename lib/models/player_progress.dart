import '../data/glitches.dart';
import 'repair_record.dart';

class PlayerProgress {
  static const defaultAgentName = 'Agent 001';
  final String agentName;
  final List<RepairRecord> repairs;

  const PlayerProgress({
    this.agentName = defaultAgentName,
    this.repairs = const [],
  });

  RepairRecord? repairFor(String id) {
    for (final repair in repairs) {
      if (repair.glitchId == id) return repair;
    }
    return null;
  }

  bool isRepaired(String id) => repairFor(id) != null;
  // Afleiden voorkomt dat XP en status elkaar kunnen tegenspreken.
  int get xp => glitches
      .where((g) => isRepaired(g.id))
      .fold(0, (total, glitch) => total + glitch.xp);
  int get repairedCount => glitches.where((g) => isRepaired(g.id)).length;
  int get level => 1 + xp ~/ 200;
  double get levelProgress => (xp % 200) / 200;
  int get stability => (repairedCount / glitches.length * 100).round();
}
