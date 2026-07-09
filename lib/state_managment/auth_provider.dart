import 'package:flutter/foundation.dart';
import '../core/api_exception.dart';
import '../core/storage_service.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// App-wide authentication state. Wrap the app root with this provider so
/// any screen can check [status] / [user] and react to sign-in/sign-out.
class AuthProvider extends ChangeNotifier {
  final _authService = AuthService();

  AuthStatus status = AuthStatus.unknown;
  User? user;
  String? errorMessage;
  bool isLoading = false;

  /// Call once at app startup: if a token is stored, fetch the current
  /// user to validate it's still valid; otherwise mark unauthenticated.
  Future<void> bootstrap() async {
    final hasToken = await StorageService.instance.hasToken();
    if (!hasToken) {
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    try {
      user = await _authService.currentUser();
      status = AuthStatus.authenticated;
    } catch (_) {
      await StorageService.instance.clear();
      status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    return _run(() async {
      user = await _authService.login(email: email, password: password);
      status = AuthStatus.authenticated;
    });
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    return _run(() async {
      user = await _authService.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      status = AuthStatus.authenticated;
    });
  }

  Future<bool> updateProfile({String? name, String? email, String? password}) async {
    return _run(() async {
      user = await _authService.updateProfile(name: name, email: email, password: password);
    });
  }

  Future<void> logout() async {
    isLoading = true;
    notifyListeners();
    try {
      await _authService.logout();
    } catch (_) {
      // Even if the network call fails, clear local state so the user
      // isn't stuck signed in on a dead token.
    }
    user = null;
    status = AuthStatus.unauthenticated;
    isLoading = false;
    notifyListeners();
  }

  /// Called by the app root when the API client detects a 401 mid-session.
  void forceSignOut() {
    user = null;
    status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await action();
      isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      errorMessage = e.displayMessage;
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      errorMessage = 'Unexpected error: $e';
      isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
