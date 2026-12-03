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

  String? _cachedBackendUrl;

  Future<String> _resolveBackendBaseUrl() async {
    if (_cachedBackendUrl != null) return _cachedBackendUrl!;
    if (kIsWeb) {
      final origin = Uri.base.origin;
      if (origin.contains('onrender.com')) {
        _cachedBackendUrl = origin;
        return origin;
      }
      if (Uri.base.host == 'localhost' || Uri.base.host == '127.0.0.1') {
        try {
          final probe = await http
              .get(Uri.parse('http://localhost:8000/health'))
              .timeout(const Duration(milliseconds: 600));
          if (probe.statusCode == 200) {
            _cachedBackendUrl = 'http://localhost:8000';
            return _cachedBackendUrl!;
          }
        } catch (_) {
          // Local backend not running; fall back to Render.
        }
      }
    }
    _cachedBackendUrl = _defaultBackendUrl;
    return _defaultBackendUrl;
  }

  Map<String, dynamic> _decodeJsonResponse(http.Response resp) {
    final text = utf8.decode(resp.bodyBytes).trim();
    if (!text.startsWith('{')) {
      throw StateError(
        'Server មិនទាន់បាន update កូដ Auth ថ្មីទេ (សូម rត់ backend ឬ push ឡើង Render)',
      );
    }
    return jsonDecode(text) as Map<String, dynamic>;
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
      try {
        final credential = await auth.signInWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        return _userToProfile(credential.user);
      } on FirebaseAuthException catch (e) {
        throw StateError(_mapFirebaseAuthError(e.code));
      }
    }

    final baseUrl = await _resolveBackendBaseUrl();
    final resp = await http
        .post(
          Uri.parse('$baseUrl/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': cleanEmail, 'password': password}),
        )
        .timeout(const Duration(seconds: 15));

    final data = _decodeJsonResponse(resp);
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
      try {
        final credential = await auth.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        await credential.user?.updateDisplayName(cleanName);
        await credential.user?.reload();
        return _userToProfile(auth.currentUser);
      } on FirebaseAuthException catch (e) {
        throw StateError(_mapFirebaseAuthError(e.code));
      }
    }

    final baseUrl = await _resolveBackendBaseUrl();
    final resp = await http
        .post(
          Uri.parse('$baseUrl/auth/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': cleanEmail,
            'password': password,
            'displayName': cleanName,
          }),
        )
        .timeout(const Duration(seconds: 15));

    final data = _decodeJsonResponse(resp);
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

    final baseUrl = await _resolveBackendBaseUrl();
    final origin = kIsWeb ? Uri.base.origin : baseUrl;
    final authUri = Uri.parse(
      '$baseUrl/auth/google/login?origin=${Uri.encodeComponent(origin)}',
    );
    await launchUrl(
      authUri,
      mode: LaunchMode.platformDefault,
      webOnlyWindowName: '_self',
    );
    return null;
  }

  Future<void> resetPassword(String email, {String? newPassword}) async {
    final auth = _auth;
    if (auth != null) {
      await auth.sendPasswordResetEmail(email: email.trim());
      return;
    }
    if (newPassword == null || newPassword.length < 6) {
      throw StateError('សូមបញ្ចូលពាក្យសម្ងាត់ថ្មីយ៉ាងតិច ៦ តួអក្សរ');
    }
    final baseUrl = await _resolveBackendBaseUrl();
    final resp = await http
        .post(
          Uri.parse('$baseUrl/auth/reset-password'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': email.trim().toLowerCase(),
            'password': newPassword,
          }),
        )
        .timeout(const Duration(seconds: 15));
    final data = _decodeJsonResponse(resp);
    if (resp.statusCode != 200) {
      throw StateError(
        data['error']?.toString() ?? 'មិនអាចកំណត់ពាក្យសម្ងាត់ថ្មីបានទេ',
      );
    }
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

  String _mapFirebaseAuthError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'អ៊ីមែល ឬពាក្យសម្ងាត់មិនត្រឹមត្រូវទេ';
      case 'email-already-in-use':
        return 'អ៊ីមែលនេះមានគណនីរួចហើយ';
      case 'weak-password':
        return 'ពាក្យសម្ងាត់ខ្សោយពេក (ត្រូវមានយ៉ាងតិច ៦ តួអក្សរ)';
      case 'invalid-email':
        return 'ទម្រង់អ៊ីមែលមិនត្រឹមត្រូវទេ';
      case 'too-many-requests':
        return 'ព្យាយាមច្រើនដងពេក សូមរង់ចាំបន្តិច';
      default:
        return 'មានបញ្ហាក្នុងការភ្ជាប់គណនី ($code)';
    }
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
