import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _user;
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  bool _isAuthenticating = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _user != null || FirebaseAuth.instance.currentUser != null;
  bool get isFaculty => _user?.role == 'faculty';
  bool get isStudent => _user?.role == 'student' || _user?.role == null;

  UserProvider() {
    FirebaseAuth.instance.authStateChanges().listen((User? firebaseUser) async {
      if (_isAuthenticating) return;
      if (firebaseUser != null && _user == null) {
        try {
          final userData = await _authService.getUserData(firebaseUser.uid);
          if (userData != null) {
            _user = userData;
            await DatabaseService().updateDailyLogin(_user!);
            final refreshed = await _authService.getUserData(firebaseUser.uid);
            if (refreshed != null) _user = refreshed;
          } else {
            _user = UserModel(
              uid: firebaseUser.uid,
              email: firebaseUser.email ?? '',
              displayName: firebaseUser.displayName,
              photoURL: firebaseUser.photoURL,
              createdAt: DateTime.now(),
            );
          }
          notifyListeners();
        } catch (e) {
          debugPrint('Error fetching user data: $e');
        }
      } else if (firebaseUser == null) {
        _user = null;
        notifyListeners();
      }
    });
  }

  Future<void> fetchUser() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) return;
    try {
      final userData = await _authService.getUserData(firebaseUser.uid);
      if (userData != null) {
        _user = userData;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Fetch error: $e');
      notifyListeners();
    }
  }

  Future<void> _syncDailyLogin(UserModel user) async {
    await DatabaseService().updateDailyLogin(user);
    final refreshed = await _authService.getUserData(user.uid);
    if (refreshed != null) {
      _user = refreshed;
    } else {
      _user = user;
    }
  }

  Future<bool> signInWithEmail(String email, String password) async {
    _isLoading = true;
    _isAuthenticating = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _authService.signInWithEmail(email, password);
      if (user != null) {
        await _syncDailyLogin(user);
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isAuthenticating = false;
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> registerWithEmail(String email, String password, String name) async {
    _isLoading = true;
    _isAuthenticating = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _authService.registerWithEmail(email, password, name);
      if (user != null) {
        _user = user;
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isAuthenticating = false;
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _isAuthenticating = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await _authService.signInWithGoogle();
      if (user != null) {
        await _syncDailyLogin(user);
        return true;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isAuthenticating = false;
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    _errorMessage = null;
    try {
      await _authService.sendPasswordResetEmail(email);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();
    await _authService.signOut();
    _user = null;
    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
