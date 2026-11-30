import 'package:flutter/widgets.dart';
import '../models/glitch.dart';
import 'auth_service.dart';

// De gewone Flutter-app kent de Unity-plugin niet. De mobiele runner levert dit scherm.
typedef ArPageBuilder =
    Widget Function(
      Glitch glitch,
      AuthService auth,
      String uid,
      int? previousDuration,
    );
typedef MissionPageBuilder =
    Widget Function(Glitch glitch, int? previousDuration);
