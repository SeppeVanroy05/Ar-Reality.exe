import 'package:reality_exe/firebase_bootstrap.dart';
import 'firebase_options.dart';
import 'unity_mission_page.dart';

Future<void> main() => runRealityApp(
  DefaultFirebaseOptions.currentPlatform,
  arPageBuilder: (glitch, auth, uid, previousDuration) => UnityMissionPage(
    glitch: glitch,
    auth: auth,
    uid: uid,
    previousDuration: previousDuration,
  ),
);
