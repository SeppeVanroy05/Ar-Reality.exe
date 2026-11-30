import '../models/player_progress.dart';

abstract class ProgressRepository {
  Stream<PlayerProgress> watch();
  Future<void> saveAgentName(String name);
  Future<void> reset();
  Future<void> importProgress(PlayerProgress legacy);
}
