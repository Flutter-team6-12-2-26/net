import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_profile.dart';

class AuthService {
  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  FirebaseAuth? get _auth => isFirebaseReady ? FirebaseAuth.instance : null;

  Stream<UserProfile?> get authStateChanges {
    final auth = _auth;
    if (auth == null) return Stream.value(null);
    return auth.authStateChanges().map(_userToProfile);
  }

  UserProfile? get currentUser => _userToProfile(_auth?.currentUser);

  Future<UserProfile?> signIn({
    required String email,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) {
      throw StateError('Firebase មិនទាន់ត្រូវបានកំណត់រចនាសម្ព័ន្ធទេ');
    }
    final credential = await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return _userToProfile(credential.user);
  }

  Future<UserProfile?> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final auth = _auth;
    if (auth == null) {
      throw StateError('Firebase មិនទាន់ត្រូវបានកំណត់រចនាសម្ព័ន្ធទេ');
    }
    final credential = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user?.updateDisplayName(displayName.trim());
    await credential.user?.reload();
    return _userToProfile(auth.currentUser);
  }

  Future<void> signOut() async {
    await _auth?.signOut();
  }

  UserProfile? _userToProfile(User? user) {
    if (user == null) return null;
    return UserProfile(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? user.email?.split('@').first ?? 'អ្នកប្រើប្រាស់',
      photoUrl: user.photoURL,
    );
  }
}
