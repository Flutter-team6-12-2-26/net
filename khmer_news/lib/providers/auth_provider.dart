import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  StreamSubscription<UserProfile?>? _authSub;

  UserProfile? _user;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService() {
    _user = _authService.currentUser;
    _restoreIfNeeded();
    if (_authService.isFirebaseReady) {
      _authSub = _authService.authStateChanges.listen((profile) {
        _user = profile;
        notifyListeners();
      });
    }
  }

  Future<void> _restoreIfNeeded() async {
    if (_user != null || _authService.isFirebaseReady) return;
    final restored = await _authService.restoreLocalSession();
    if (restored != null) {
      _user = restored;
      notifyListeners();
    }
  }

  Future<void> ensureRestored() async {
    await _restoreIfNeeded();
  }

  UserProfile? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> signIn(String email, String password) async {
    return _runAuthAction(
      () => _authService.signIn(email: email, password: password),
    );
  }

  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    return _runAuthAction(
      () => _authService.register(
        email: email,
        password: password,
        displayName: displayName,
      ),
    );
  }

  Future<bool> signInWithGoogle() async {
    return _runAuthAction(() => _authService.signInWithGoogle());
  }

  Future<void> resetPassword(String email, {String? newPassword}) async {
    await _authService.resetPassword(email, newPassword: newPassword);
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    notifyListeners();
  }

  Future<bool> _runAuthAction(Future<UserProfile?> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await action();
      return _user != null;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Bad state: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
