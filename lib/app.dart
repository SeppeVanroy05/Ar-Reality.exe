import 'package:flutter/material.dart';

import 'pages/auth_gate.dart';
import 'pages/game_session.dart';
import 'services/ar_page_builder.dart';
import 'services/auth_service.dart';
import 'services/game_service.dart';
import 'theme/app_theme.dart';

class RealityApp extends StatelessWidget {
  final ArPageBuilder? arPageBuilder;
  final AuthService? auth;
  final GameService? game;
  final String startupError;

  const RealityApp({
    super.key,
    this.arPageBuilder,
    this.auth,
    this.game,
    this.startupError = 'Firebase kon niet starten. Herstart de app.',
  });

  @override
  Widget build(BuildContext context) {
    final game = this.game;
    final auth = this.auth;
    return MaterialApp(
      title: 'REALITY.EXE',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.create(Brightness.light),
      darkTheme: AppTheme.create(Brightness.dark),
      themeMode: ThemeMode.dark,
      home: game != null
          ? GameSession(game: game)
          : auth != null
          ? AuthGate(auth: auth, arPageBuilder: arPageBuilder)
          : Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(startupError, textAlign: TextAlign.center),
                ),
              ),
            ),
    );
  }
}
