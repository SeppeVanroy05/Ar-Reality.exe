import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../repositories/firestore_progress_repository.dart';
import '../repositories/legacy_progress_repository.dart';
import '../services/ar_page_builder.dart';
import '../services/auth_service.dart';
import '../services/game_service.dart';
import 'game_session.dart';
import 'login_page.dart';

class AuthGate extends StatelessWidget {
  final AuthService auth;
  final ArPageBuilder? arPageBuilder;

  const AuthGate({super.key, required this.auth, this.arPageBuilder});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: auth.authChanges,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const Scaffold(
          body: Center(
            child: Text('De accountsessie kon niet worden geladen.'),
          ),
        );
      }
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final user = snapshot.data;
      if (user == null) return LoginPage(auth: auth);
      return _SignedInSession(
        key: ValueKey(user.uid),
        uid: user.uid,
        auth: auth,
        arPageBuilder: arPageBuilder,
      );
    },
  );
}

class _SignedInSession extends StatefulWidget {
  final String uid;
  final AuthService auth;
  final ArPageBuilder? arPageBuilder;

  const _SignedInSession({
    super.key,
    required this.uid,
    required this.auth,
    this.arPageBuilder,
  });

  @override
  State<_SignedInSession> createState() => _SignedInSessionState();
}

class _SignedInSessionState extends State<_SignedInSession> {
  late final _game = GameService(
    FirestoreProgressRepository(
      FirebaseFirestore.instanceFor(app: widget.auth.app),
      widget.uid,
    ),
  );
  late final _legacy = LegacyProgressRepository(widget.auth.projectId);

  @override
  void dispose() {
    _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arPageBuilder = widget.arPageBuilder;
    return GameSession(
      game: _game,
      legacy: _legacy,
      arPageBuilder: arPageBuilder == null
          ? null
          : (glitch, previousDuration) => arPageBuilder(
              glitch,
              widget.auth,
              widget.uid,
              previousDuration,
            ),
      onSignOut: widget.auth.signOut,
    );
  }
}
