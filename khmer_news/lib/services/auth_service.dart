import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/user_profile.dart';

class AuthService {
  static const _localUserKey = 'khmer_news_local_user_v1';
  static const _lastGoogleTokenKey = 'khmer_news_last_google_token_v1';
  static const _defaultBackendUrl = 'https://net-tgrv.onrender.com';

  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  FirebaseAuth? get _auth => isFirebaseReady ? FirebaseAuth.instance : null;

  String get _backendBaseUrl {
    if (kIsWeb) {
      final origin = Uri.base.origin;
      if (origin.contains('onrender.com')) {
        return origin;
      }
    }
    return _defaultBackendUrl;
  }

  Stream<UserProfile?> get authStateChanges {
    final auth = _auth;
    if (auth == null) return Stream.value(null);
    return auth.authStateChanges().map(_userToProfile);
  }

  UserProfile? get currentUser => _userToProfile(_auth?.currentUser);

  /// Parses `#google_auth=<base64url>` returned by `/auth/google/callback`.
  Future<UserProfile?> consumePendingGoogleRedirect() async {
    if (!kIsWeb) return null;
    final fragment = Uri.base.fragment;
    if (!fragment.contains('google_auth=')) return null;

    try {
      final rawToken = Uri.splitQueryString(fragment)['google_auth'];
      if (rawToken == null || rawToken.isEmpty) return null;
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(_lastGoogleTokenKey) == rawToken) return null;
      final normalized = base64Url.normalize(rawToken);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final map = jsonDecode(decoded) as Map<String, dynamic>;
      final profile = UserProfile.fromMap(map);
      await prefs.setString(_lastGoogleTokenKey, rawToken);
      await _saveLocalSession(profile);
      return profile;
    } catch (_) {
      return null;
    }
  }

  /// Restores a locally persisted session when Firebase is not configured.
  Future<UserProfile?> restoreLocalSession() async {
    if (isFirebaseReady) return currentUser;
    final fromGoogle = await consumePendingGoogleRedirect();
    if (fromGoogle != null) return fromGoogle;

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_localUserKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserProfile.fromMap(map);
    } catch (_) {
      return null;
    }
  }

  Future<UserProfile?> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final auth = _auth;
    if (auth != null) {
      final credential = await auth.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      return _userToProfile(credential.user);
    }

    final resp = await http
        .post(
          Uri.parse('$_backendBaseUrl/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': cleanEmail, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    if (resp.statusCode != 200) {
      throw StateError(data['error']?.toString() ?? 'ចូលគណនីមិនបានជោគជ័យ');
    }

    final profile = UserProfile.fromMap(data);
    await _saveLocalSession(profile);
    return profile;
  }

  Future<UserProfile?> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final cleanName = displayName.trim();
    final auth = _auth;
    if (auth != null) {
      final credential = await auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      await credential.user?.updateDisplayName(cleanName);
      await credential.user?.reload();
      return _userToProfile(auth.currentUser);
    }

    final resp = await http
        .post(
          Uri.parse('$_backendBaseUrl/auth/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': cleanEmail,
            'password': password,
            'displayName': cleanName,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    if (resp.statusCode != 200) {
      throw StateError(data['error']?.toString() ?? 'ចុះឈ្មោះមិនបានជោគជ័យ');
    }

    final profile = UserProfile.fromMap(data);
    await _saveLocalSession(profile);
    return profile;
  }

  Future<UserProfile?> signInWithGoogle() async {
    final auth = _auth;
    if (auth != null) {
      final provider = GoogleAuthProvider()..addScope('email');
      final credential = kIsWeb
          ? await auth.signInWithPopup(provider)
          : await auth.signInWithProvider(provider);
      return _userToProfile(credential.user);
    }

    final origin = kIsWeb ? Uri.base.origin : _backendBaseUrl;
    final authUri = Uri.parse(
      '$_backendBaseUrl/auth/google/login?origin=${Uri.encodeComponent(origin)}',
    );
    await launchUrl(
      authUri,
      mode: LaunchMode.platformDefault,
      webOnlyWindowName: '_self',
    );
    return null;
  }

  Future<void> resetPassword(String email) async {
    final auth = _auth;
    if (auth == null) return;
    await auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    await _auth?.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_localUserKey);
  }

  Future<void> _saveLocalSession(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localUserKey, jsonEncode(profile.toMap()));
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
