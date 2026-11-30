import 'dart:async';

import 'package:reality_exe/models/player_progress.dart';
import 'package:reality_exe/repositories/progress_repository.dart';

class MemoryProgressRepository implements ProgressRepository {
  final _changes = StreamController<PlayerProgress>.broadcast();
  PlayerProgress _progress = const PlayerProgress();

  @override
  Stream<PlayerProgress> watch() async* {
    yield _progress;
    yield* _changes.stream;
  }

  void publish(PlayerProgress progress) {
    _progress = progress;
    _changes.add(progress);
  }

  @override
  Future<void> saveAgentName(String name) async {
    publish(PlayerProgress(agentName: name, repairs: _progress.repairs));
  }

  @override
  Future<void> reset() async {
    publish(PlayerProgress(agentName: _progress.agentName));
  }

  @override
  Future<void> importProgress(PlayerProgress legacy) async {
    publish(legacy);
  }

  Future<void> close() => _changes.close();
}
