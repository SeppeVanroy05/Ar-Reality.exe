import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthService {
  final FirebaseAuth _auth;

  AuthService(this._auth);

  late final authChanges = _auth.authStateChanges();
  FirebaseApp get app => _auth.app;
  String get projectId => app.options.projectId;

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() => _auth.signOut();

  Future<String> freshIdToken(String uid) async {
    final user = _auth.currentUser;
    if (user == null || user.uid != uid) throw StateError('Sessie verlopen.');
    final token = await user.getIdToken(true);
    if (token == null || _auth.currentUser?.uid != uid) {
      throw StateError('Sessie verlopen.');
    }
    return token;
  }
}
