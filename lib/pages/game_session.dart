import 'package:flutter/material.dart';

import '../repositories/legacy_progress_repository.dart';
import '../services/ar_page_builder.dart';
import '../services/game_service.dart';
import 'home_page.dart';

class GameSession extends StatefulWidget {
  final GameService game;
  final LegacyProgressRepository? legacy;
  final MissionPageBuilder? arPageBuilder;
  final Future<void> Function()? onSignOut;

  const GameSession({
    super.key,
    required this.game,
    this.legacy,
    this.arPageBuilder,
    this.onSignOut,
  });

  @override
  State<GameSession> createState() => _GameSessionState();
}

class _GameSessionState extends State<GameSession> {
  @override
  void initState() {
    super.initState();
    widget.game.watchProgress();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.game,
    builder: (context, _) {
      if (widget.game.hasProgress) {
        // Alle routes horen bij de ingelogde gebruiker.
        return NavigatorPopHandler<Object?>(
          onPopWithResult: (result) =>
              _navigatorKey.currentState!.maybePop(result),
          child: Navigator(
            key: _navigatorKey,
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (_) => HomePage(
                game: widget.game,
                legacy: widget.legacy,
                arPageBuilder: widget.arPageBuilder,
                onSignOut: widget.onSignOut,
              ),
            ),
          ),
        );
      }
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: widget.game.hasLoadError
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Voortgang laden is niet gelukt.'),
                      FilledButton(
                        onPressed: widget.game.watchProgress,
                        child: const Text('Opnieuw proberen'),
                      ),
                      if (widget.onSignOut != null)
                        TextButton(
                          onPressed: widget.onSignOut,
                          child: const Text('Afmelden'),
                        ),
                    ],
                  )
                : const CircularProgressIndicator(),
          ),
        ),
      );
    },
  );

  final _navigatorKey = GlobalKey<NavigatorState>();
}
