import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/glitches.dart';
import '../models/player_progress.dart';
import '../models/repair_record.dart';
import 'progress_repository.dart';

class FirestoreProgressRepository implements ProgressRepository {
  final FirebaseFirestore _firestore;
  final String uid;

  FirestoreProgressRepository(this._firestore, this.uid);

  DocumentReference<Map<String, dynamic>> get _user =>
      _firestore.collection('users').doc(uid);
  CollectionReference<Map<String, dynamic>> get _repairs =>
      _user.collection('repairs');

  @override
  Stream<PlayerProgress> watch() {
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? userSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? repairsSub;
    String? name;
    List<RepairRecord>? repairs;
    late final StreamController<PlayerProgress> controller;

    void publish() {
      if (name != null && repairs != null) {
        controller.add(PlayerProgress(agentName: name!, repairs: repairs!));
      }
    }

    controller = StreamController<PlayerProgress>(
      onListen: () {
        userSub = _user.snapshots().listen((snapshot) {
          name =
              snapshot.data()?['agentName'] as String? ??
              PlayerProgress.defaultAgentName;
          publish();
        }, onError: controller.addError);
        repairsSub = _repairs
            .orderBy('repairedAt', descending: true)
            .snapshots()
            .listen((snapshot) {
              repairs = snapshot.docs
                  .map((doc) {
                    final data = doc.data();
                    return RepairRecord(
                      glitchId: doc.id,
                      repairedAt: (data['repairedAt'] as Timestamp).toDate(),
                      durationSeconds: data['durationSeconds'] as int,
                    );
                  })
                  .toList(growable: false);
              publish();
            }, onError: controller.addError);
      },
      onCancel: () async {
        await userSub?.cancel();
        await repairsSub?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<void> saveAgentName(String name) => _user.set({'agentName': name});

  @override
  Future<void> reset() async {
    final batch = _firestore.batch();
    for (final glitch in glitches) {
      batch.delete(_repairs.doc(glitch.id));
    }
    await batch.commit();
  }

  @override
  Future<void> importProgress(PlayerProgress legacy) async {
    final name = legacy.agentName.trim();
    final records = legacy.repairs
        .where(
          (record) =>
              glitches.any((glitch) => glitch.id == record.glitchId) &&
              record.durationSeconds >= 0 &&
              record.durationSeconds <= 86400,
        )
        .toList();
    await _firestore.runTransaction((transaction) async {
      final profile = await transaction.get(_user);
      final missing = <RepairRecord>[];
      for (final record in records) {
        if (!(await transaction.get(_repairs.doc(record.glitchId))).exists) {
          missing.add(record);
        }
      }
      if (!profile.exists &&
          name != PlayerProgress.defaultAgentName &&
          name.length >= 2 &&
          name.length <= 24) {
        transaction.set(_user, {'agentName': name});
      }
      for (final record in missing) {
        transaction.set(_repairs.doc(record.glitchId), {
          'repairedAt': Timestamp.fromDate(record.repairedAt),
          'durationSeconds': record.durationSeconds,
        });
      }
    });
  }
}
