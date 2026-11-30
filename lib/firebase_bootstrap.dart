import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'services/ar_page_builder.dart';
import 'services/auth_service.dart';

const demoProjectId = 'demo-reality-exe';

Future<void> runRealityApp(
  FirebaseOptions options, {
  ArPageBuilder? arPageBuilder,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  const useEmulators = bool.fromEnvironment('FIREBASE_EMULATOR');
  try {
    final app = await Firebase.initializeApp(
      options: useEmulators ? null : options,
      demoProjectId: useEmulators ? demoProjectId : null,
    );
    final auth = FirebaseAuth.instanceFor(app: app);
    if (useEmulators) {
      final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
          ? '10.0.2.2'
          : '127.0.0.1';
      await auth.useAuthEmulator(host, 9099, automaticHostMapping: false);
      FirebaseFirestore.instanceFor(
        app: app,
      ).useFirestoreEmulator(host, 8080, automaticHostMapping: false);
    }
    runApp(RealityApp(auth: AuthService(auth), arPageBuilder: arPageBuilder));
  } catch (error) {
    debugPrint('Firebase kon niet starten: ${error.runtimeType}');
    runApp(const RealityApp());
  }
}
