import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/player_progress.dart';
import '../models/repair_record.dart';

class LegacyProgressRepository {
  final String projectId;
  final _preferences = SharedPreferencesAsync();

  LegacyProgressRepository(this.projectId);

  String get _importKey => 'reality_legacy_imported_$projectId';

  Future<PlayerProgress?> load() async {
    if (await _preferences.getBool(_importKey) == true) return null;
    final progress = kIsWeb ? await _readBrowser() : await _readSqlite();
    if (progress.repairs.isEmpty &&
        progress.agentName == PlayerProgress.defaultAgentName) {
      return null;
    }
    return progress;
  }

  Future<void> markImported() => _preferences.setBool(_importKey, true);

  Future<PlayerProgress> _readBrowser() async {
    final stored = await _preferences.getString('reality_repairs');
    final rows = stored == null ? <dynamic>[] : jsonDecode(stored) as List;
    return PlayerProgress(
      agentName:
          await _preferences.getString('reality_agent') ??
          PlayerProgress.defaultAgentName,
      repairs: rows
          .map((row) => RepairRecord.fromLegacyMap(row as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<PlayerProgress> _readSqlite() async {
    final location = path.join(await getDatabasesPath(), 'reality_exe.db');
    if (!await databaseExists(location)) return const PlayerProgress();
    final database = await openDatabase(location, readOnly: true);
    try {
      final rows = await database.query('repairs');
      final names = await database.query(
        'settings',
        where: 'name = ?',
        whereArgs: ['agent_name'],
      );
      return PlayerProgress(
        agentName: names.isEmpty
            ? PlayerProgress.defaultAgentName
            : names.first['value'] as String,
        repairs: rows.map(RepairRecord.fromLegacyMap).toList(),
      );
    } finally {
      await database.close();
    }
  }
}
