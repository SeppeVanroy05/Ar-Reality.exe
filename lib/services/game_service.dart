import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/player_progress.dart';
import '../repositories/progress_repository.dart';

class GameService extends ChangeNotifier {
  final ProgressRepository _repository;
  StreamSubscription<PlayerProgress>? _subscription;

  GameService(this._repository);

  PlayerProgress? _progress;
  PlayerProgress get progress => _progress!;
  bool get hasProgress => _progress != null;
  bool _hasLoadError = false;
  bool get hasLoadError => _hasLoadError;

  void watchProgress() {
    _subscription?.cancel();
    _subscription = _repository.watch().listen(
      (progress) {
        _progress = progress;
        _hasLoadError = false;
        notifyListeners();
      },
      onError: (Object error) {
        _hasLoadError = true;
        notifyListeners();
      },
    );
    _hasLoadError = false;
    notifyListeners();
  }

  Future<void> renameAgent(String value) async {
    final name = value.trim();
    if (name.length < 2 || name.length > 24) {
      throw const FormatException('Gebruik 2 tot 24 tekens.');
    }
    await _repository.saveAgentName(name);
  }

  Future<void> resetProgress() => _repository.reset();

  Future<void> importProgress(PlayerProgress legacy) =>
      _repository.importProgress(legacy);

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
