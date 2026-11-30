import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reality_exe/data/glitches.dart';
import 'package:reality_exe/models/player_progress.dart';
import 'package:reality_exe/models/repair_record.dart';
import 'package:reality_exe/repositories/legacy_progress_repository.dart';
import 'package:reality_exe/services/game_service.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support/memory_progress_repository.dart';

void main() {
  test('Firestore-updates bepalen XP, level en wereldstabiliteit', () async {
    final repository = MemoryProgressRepository();
    final game = GameService(repository)..watchProgress();
    addTearDown(repository.close);
    addTearDown(game.dispose);
    await pumpEventQueue();
    expect(game.progress.stability, 0);

    final records = [
      for (final glitch in glitches)
        RepairRecord(
          glitchId: glitch.id,
          repairedAt: DateTime(2026),
          durationSeconds: 12,
        ),
    ];
    repository.publish(PlayerProgress(repairs: [...records, records.first]));
    await pumpEventQueue();
    expect(game.progress.xp, 450);
    expect(game.progress.level, 3);
    expect(game.progress.stability, 100);
  });

  test('Naam opslaan, valideren en bewaren bij wissen van voortgang', () async {
    final repository = MemoryProgressRepository();
    final game = GameService(repository)..watchProgress();
    addTearDown(repository.close);
    addTearDown(game.dispose);
    await pumpEventQueue();
    await expectLater(game.renameAgent('x'), throwsFormatException);
    await game.renameAgent('  Seppe  ');
    await game.resetProgress();
    await pumpEventQueue();
    expect(game.progress.agentName, 'Seppe');
    expect(game.progress.xp, 0);
  });

  test(
    'Oude SQLite-voortgang kan worden ingelezen zonder ze te wissen',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final previousPreferences = SharedPreferencesAsyncPlatform.instance;
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      addTearDown(
        () => SharedPreferencesAsyncPlatform.instance = previousPreferences,
      );
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final directory = await Directory.systemTemp.createTemp(
        'reality-legacy-test',
      );
      addTearDown(() => directory.delete(recursive: true));
      await databaseFactory.setDatabasesPath(directory.path);
      final database = await databaseFactory.openDatabase(
        '${directory.path}/reality_exe.db',
      );
      await database.execute(
        'CREATE TABLE repairs (glitch_id TEXT PRIMARY KEY, repaired_at TEXT, duration_seconds INTEGER)',
      );
      await database.execute(
        'CREATE TABLE settings (name TEXT PRIMARY KEY, value TEXT)',
      );
      await database.insert('settings', {
        'name': 'agent_name',
        'value': 'Agent Test',
      });
      await database.insert('repairs', {
        'glitch_id': 'glitch_001',
        'repaired_at': '2026-10-31T08:00:00Z',
        'duration_seconds': 21,
      });
      await database.close();

      final legacy = LegacyProgressRepository('demo-reality-exe');
      final progress = await legacy.load();
      expect(progress?.agentName, 'Agent Test');
      expect(progress?.repairs.single.durationSeconds, 21);
      await legacy.markImported();
      expect(await legacy.load(), isNull);
      expect(await databaseFactory.databaseExists(database.path), isTrue);
    },
  );
}
