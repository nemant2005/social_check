import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/constants/firestorePaths.dart';
import '../services/firestoreService.dart';

/// Admin sign-in. A signed-in account is an admin only if
/// `admins/{uid}` exists in Firestore. Security rules enforce the same check.
class AuthController extends ChangeNotifier {
  AuthController(this._firestore, {FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance {
    _sub = _auth.authStateChanges().listen(_onUser);
  }

  final FirestoreService _firestore;
  final FirebaseAuth _auth;
  StreamSubscription<User?>? _sub;

  bool _isAdmin = false;
  bool get isAdmin => _isAdmin;
  String? get email => _auth.currentUser?.email;

  Future<bool> _checkAdmin(String uid) async {
    final doc = await _firestore
        .collection(FirestorePaths.admins)
        .doc(uid)
        .get()
        .timeout(const Duration(seconds: 10));
    return doc.exists;
  }

  // Restores admin mode when the app restarts with a saved session.
  Future<void> _onUser(User? user) async {
    var admin = false;
    if (user != null) {
      try {
        admin = await _checkAdmin(user.uid);
      } catch (e) {
        debugPrint('Admin check failed: $e');
      }
    }
    if (_auth.currentUser?.uid != user?.uid) return;
    _isAdmin = admin;
    notifyListeners();
  }

  /// Returns null on success, or a message to show in the form.
  Future<String?> signIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      if (!await _checkAdmin(cred.user!.uid)) {
        await _auth.signOut();
        return 'This account is not an admin.';
      }
      _isAdmin = true;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code == 'network-request-failed'
          ? 'No internet connection. Try again.'
          : 'Could not sign in. Check your email and password.';
    } catch (e) {
      debugPrint('signIn failed: $e');
      await _auth.signOut();
      return 'Could not verify admin access. Try again.';
    }
  }

  Future<void> signOut() => _auth.signOut();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}