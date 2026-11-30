import 'dart:convert';
import 'dart:math';
import '../models/ar_result.dart';
import '../models/glitch.dart';

// Klein berichtcontract, los van de Unity-plugin. Daardoor kunnen we dit testen.
class ArBridge {
  final Glitch glitch;
  final String sessionId;
  int? _durationSeconds;
  bool _saved = false;
  ArBridge(this.glitch) : sessionId = _newSessionId();

  static String _newSessionId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  Map<String, Object> get _session => {
    'version': 1,
    'glitchId': glitch.id,
    'sessionId': sessionId,
  };

  String startMessage({int? previousDuration}) => jsonEncode({
    'type': 'start',
    ..._session,
    'previousDuration': previousDuration ?? -1,
  });

  bool matchesSession(Map<String, dynamic> data) =>
      data['version'] == 1 &&
      data['glitchId'] == glitch.id &&
      data['sessionId'] == sessionId;

  bool acceptCompletion(Map<String, dynamic> data) {
    final seconds = data['durationSeconds'];
    if (_durationSeconds != null ||
        data['type'] != 'completed' ||
        !matchesSession(data) ||
        data['steps'] != glitch.steps ||
        seconds is! int ||
        seconds < 0 ||
        seconds > 86400) {
      return false;
    }
    _durationSeconds = seconds;
    return true;
  }

  String saveMessage({
    required String projectId,
    required String uid,
    required String idToken,
  }) => jsonEncode({
    ..._session,
    'projectId': projectId,
    'uid': uid,
    'idToken': idToken,
  });

  ArResult? acceptSave(Map<String, dynamic> data) {
    final duration = _durationSeconds;
    final newRepair = data['newRepair'];
    if (_saved ||
        duration == null ||
        data['type'] != 'saved' ||
        !matchesSession(data) ||
        newRepair is! bool) {
      return null;
    }
    _saved = true;
    return ArResult(
      glitchId: glitch.id,
      durationSeconds: duration,
      newRepair: newRepair,
    );
  }
}
