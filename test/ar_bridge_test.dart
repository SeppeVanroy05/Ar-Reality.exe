import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:reality_exe/data/glitches.dart';
import 'package:reality_exe/services/ar_bridge.dart';

void main() {
  test('Alleen het voltooien van de huidige puzzel vraagt opslag aan', () {
    final bridge = ArBridge(glitches.first);
    final result = <String, Object>{
      'type': 'completed',
      'version': 1,
      'glitchId': 'glitch_001',
      'sessionId': bridge.sessionId,
      'steps': 3,
      'durationSeconds': 20,
    };
    expect(
      bridge.acceptCompletion({...result, 'sessionId': 'oude-sessie'}),
      isFalse,
    );
    expect(
      bridge.acceptCompletion({...result, 'glitchId': 'glitch_002'}),
      isFalse,
    );
    expect(bridge.acceptCompletion({...result, 'steps': 2}), isFalse);
    expect(
      bridge.acceptCompletion({...result, 'durationSeconds': -1}),
      isFalse,
    );
    expect(
      bridge.acceptCompletion({...result, 'durationSeconds': 2.5}),
      isFalse,
    );
    expect(bridge.acceptCompletion({...result, 'version': 2}), isFalse);
    expect(bridge.acceptCompletion(result), isTrue);
    expect(bridge.acceptCompletion(result), isFalse);
  });

  test('Enkel een geldig Firestore-antwoord rondt dezelfde missie af', () {
    final bridge = ArBridge(glitches.first);
    final completed = <String, Object>{
      'type': 'completed',
      'version': 1,
      'glitchId': bridge.glitch.id,
      'sessionId': bridge.sessionId,
      'steps': 3,
      'durationSeconds': 20,
    };
    final saved = {...completed, 'type': 'saved', 'newRepair': false};
    expect(bridge.acceptSave(saved), isNull);
    expect(bridge.acceptCompletion(completed), isTrue);
    expect(bridge.acceptSave({...saved, 'type': 'saveError'}), isNull);
    expect(bridge.acceptSave({...saved, 'sessionId': 'oude-sessie'}), isNull);
    final result = bridge.acceptSave(saved);
    expect(result?.newRepair, isFalse);
    expect(result?.durationSeconds, 20);
    expect(bridge.acceptSave(saved), isNull);
  });

  test(
    'Elke missie heeft een eigen sessie en het token zit enkel in de opslagvraag',
    () {
      final first = ArBridge(glitches.first);
      final second = ArBridge(glitches.first);
      expect(first.sessionId, isNot(second.sessionId));
      final start = jsonDecode(first.startMessage(previousDuration: 22)) as Map;
      expect(start['glitchId'], 'glitch_001');
      expect(start['sessionId'], first.sessionId);
      expect(start['previousDuration'], 22);
      expect(start.containsKey('idToken'), isFalse);

      final save =
          jsonDecode(
                first.saveMessage(
                  uid: 'tester',
                  projectId: 'example-project',
                  idToken: 'temporary-token',
                ),
              )
              as Map;
      expect(save['sessionId'], first.sessionId);
      expect(save['glitchId'], first.glitch.id);
      expect(save['idToken'], 'temporary-token');
    },
  );
}
