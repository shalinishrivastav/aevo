import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Authentication provider using Firebase Auth
/// Manages user authentication state and login/signup operations
class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;

  User? get currentUser => _user;

  AuthProvider() {
    debugPrint('AuthProvider initialized');
    // Initialize with current user
    _user = _auth.currentUser;
    debugPrint('Initial user: ${_user?.uid ?? 'null'}');

    // Listen to authentication state changes
    _auth.authStateChanges().listen((User? user) {
      debugPrint('Auth state changed: ${user?.uid ?? 'null'}');
      _user = user;
      notifyListeners();
    });
  }

  /// Sign in with email and password
  Future<bool> signIn(String email, String password) async {
    try {
      debugPrint('Attempting to sign in with email: $email');
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      debugPrint('Sign in successful for user: ${credential.user?.uid}');
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('Login error: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected login error: $e');
      return false;
    }
  }

  /// Sign up with email and password
  Future<bool> signUp(String email, String password, {String? name}) async {
    try {
      debugPrint('Attempting to sign up with email: $email');
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update user display name if provided
      if (name != null && name.isNotEmpty && credential.user != null) {
        try {
          await credential.user!.updateDisplayName(name);
          await credential.user!.reload();
          debugPrint('Display name updated: $name');
        } catch (e) {
          debugPrint('Failed to update display name: $e');
          // Continue with signup even if name update fails
        }
      }

      debugPrint('Sign up successful for user: ${credential.user?.uid}');
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('Signup error: ${e.code} - ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected signup error: $e');
      return false;
    }
  }

  /// Update display name and reload
  Future<void> updateDisplayName(String name) async {
    if (_user == null) return;
    await _user!.updateDisplayName(name);
    await _user!.reload();
    _user = _auth.currentUser;
    notifyListeners();
  }

  /// Force reload current user
  Future<void> reloadUser() async {
    if (_user == null) return;
    await _user!.reload();
    _user = _auth.currentUser;
    notifyListeners();
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Get current user's display name
  String? get displayName => _user?.displayName;

  /// Get current user's email
  String? get userEmail => _user?.email;

  /// Get current user's profile image URL
  String? get profileImageUrl => _user?.photoURL;
}
