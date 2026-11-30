import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_embed_unity/flutter_embed_unity.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:reality_exe/firebase_bootstrap.dart';
import 'package:reality_exe/models/ar_result.dart';
import 'package:reality_exe/models/glitch.dart';
import 'package:reality_exe/services/ar_bridge.dart';
import 'package:reality_exe/services/auth_service.dart';

class UnityMissionPage extends StatefulWidget {
  final Glitch glitch;
  final AuthService auth;
  final String uid;
  final int? previousDuration;
  const UnityMissionPage({
    super.key,
    required this.glitch,
    required this.auth,
    required this.uid,
    this.previousDuration,
  });
  @override
  State<UnityMissionPage> createState() => _UnityMissionPageState();
}

class _UnityMissionPageState extends State<UnityMissionPage>
    with WidgetsBindingObserver {
  late ArBridge _bridge;
  Timer? _handshake;
  Timer? _completion;
  Timer? _saveTimeout;
  bool _cameraAllowed = false;
  bool _checkingPermission = true;
  bool _started = false;
  String? _error;
  String? _saveError;
  bool _saving = false;
  bool _saved = false;
  int _attempts = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bridge = ArBridge(widget.glitch);
    _requestCamera();
  }

  Future<void> _requestCamera() async {
    setState(() {
      _checkingPermission = true;
      _error = null;
    });
    try {
      final status = await Permission.camera.request();
      if (!mounted) return;
      setState(() {
        _cameraAllowed = status.isGranted;
        _checkingPermission = false;
        if (!_cameraAllowed) {
          _error =
              'Cameratoegang is nodig om je kaart te herkennen. '
              'Sta de camera toe in de instellingen en probeer opnieuw.';
        }
      });
      if (_cameraAllowed) _startHandshake();
    } catch (_) {
      if (mounted) {
        setState(() {
          _checkingPermission = false;
          _error = 'De camera kon niet worden geopend. Probeer opnieuw.';
        });
      }
    }
  }

  void _startHandshake() {
    _handshake?.cancel();
    _attempts = 0;
    // Ping werkt ook wanneer Unity al geladen is van een vorige missie.
    resumeUnity();
    _handshake = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _started) return;
      if (++_attempts > 45) {
        _handshake?.cancel();
        setState(
          () => _error =
              'Unity reageert niet. Controleer de Unity-export en Vuforia-instellingen.',
        );
        return;
      }
      sendToUnity('RealityBridge', 'Ping', '');
    });
  }

  void _onMessage(String message) {
    if (!mounted || _error != null) return;
    try {
      final data = jsonDecode(message);
      if (data is! Map<String, dynamic>) return;
      if (data['type'] == 'error' && !_started) {
        _handshake?.cancel();
        setState(
          () => _error = data['message'] is String
              ? data['message'] as String
              : 'Unity kon niet starten.',
        );
        return;
      }
      if (data['type'] == 'ready' && data['version'] == 1 && !_started) {
        _handshake?.cancel();
        sendToUnity(
          'RealityBridge',
          'BeginMission',
          _bridge.startMessage(previousDuration: widget.previousDuration),
        );
        setState(() => _started = true);
        return;
      }
      if (_bridge.acceptCompletion(data)) {
        unawaited(_saveRepair());
        return;
      }
      if (data['type'] == 'saveError' &&
          _bridge.matchesSession(data) &&
          _saving) {
        _showSaveError('Opslaan in Firestore is niet gelukt. Probeer opnieuw.');
        return;
      }
      final result = _bridge.acceptSave(data);
      if (result != null) {
        _saveTimeout?.cancel();
        setState(() {
          _saving = false;
          _saved = true;
          _saveError = null;
        });
        // Toon ook het slot van de Unity-animatie voordat we teruggaan.
        _completion = Timer(const Duration(milliseconds: 1200), () {
          if (mounted) Navigator.of(context).pop(result);
        });
      }
    } on FormatException {
      // Een ander Unity-bericht is geen geldig missieresultaat.
    }
  }

  Future<void> _saveRepair() async {
    if (_saving || _saved) return;
    if (widget.auth.projectId == demoProjectId) {
      _showSaveError(
        'Gebruik het Firebase-cloudproject om AR-missies te bewaren.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final token = await widget.auth
          .freshIdToken(widget.uid)
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      sendToUnity(
        'RealityBridge',
        'SaveRepair',
        _bridge.saveMessage(
          projectId: widget.auth.projectId,
          uid: widget.uid,
          idToken: token,
        ),
      );
      _saveTimeout = Timer(const Duration(seconds: 25), () {
        _showSaveError('Firestore reageert niet. Probeer opnieuw.');
      });
    } catch (_) {
      if (mounted) {
        _showSaveError('Je Firebase-sessie kon niet worden vernieuwd.');
      }
    }
  }

  void _showSaveError(String message) {
    _saveTimeout?.cancel();
    setState(() {
      _saving = false;
      _saveError = message;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_cameraAllowed) return;
    if (state == AppLifecycleState.resumed) {
      resumeUnity();
    } else if (state == AppLifecycleState.paused) {
      pauseUnity();
    }
  }

  @override
  void dispose() {
    _handshake?.cancel();
    _completion?.cancel();
    _saveTimeout?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    if (_cameraAllowed) {
      sendToUnity('RealityBridge', 'EndMission', '');
      pauseUnity();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope<ArResult>(
    canPop: !_saving && !_saved,
    child: Scaffold(
      appBar: AppBar(title: Text(widget.glitch.name)),
      body: SafeArea(
        child: _checkingPermission
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 48),
                      const SizedBox(height: 16),
                      Text(_error!),
                      const SizedBox(height: 16),
                      if (!_cameraAllowed) ...[
                        TextButton(
                          onPressed: openAppSettings,
                          child: const Text('Open instellingen'),
                        ),
                        FilledButton(
                          onPressed: _requestCamera,
                          child: const Text('Opnieuw proberen'),
                        ),
                      ],
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Terug naar missie'),
                      ),
                    ],
                  ),
                ),
              )
            : Column(
                children: [
                  Expanded(child: EmbedUnity(onMessageFromUnity: _onMessage)),
                  if (!_started || _saving || _saved || _saveError != null)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _saveError ??
                                  (_saved
                                      ? 'Herstelling opgeslagen.'
                                      : _saving
                                      ? 'Herstelling bewaren…'
                                      : 'Unity en Vuforia starten…'),
                            ),
                          ),
                          if (_saveError != null &&
                              widget.auth.projectId != demoProjectId)
                            TextButton(
                              onPressed: _saveRepair,
                              child: const Text('Opslaan opnieuw proberen'),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
      ),
    ),
  );
}
