import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthUserProfile {
  final String? uid;
  final String name;
  final String email;
  final bool isGuest;

  const AuthUserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.isGuest,
  });
}

class AuthFailure implements Exception {
  final String message;

  const AuthFailure(this.message);

  @override
  String toString() => message;
}

abstract class AuthService {
  AuthUserProfile? get currentUser;

  Future<AuthUserProfile> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthUserProfile> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  });

  Future<AuthUserProfile> signInWithGoogle();

  Future<AuthUserProfile> continueAsGuest();

  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  final FirebaseAuth _auth;
  bool _googleInitialized = false;

  FirebaseAuthService({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  @override
  AuthUserProfile? get currentUser {
    final user = _auth.currentUser;
    if (user == null) {
      return null;
    }
    return _fromFirebaseUser(user);
  }

  @override
  Future<AuthUserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw const AuthFailure('Could not load user profile after sign in.');
      }
      return _fromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e));
    } catch (_) {
      throw const AuthFailure('Unable to sign in right now. Please try again.');
    }
  }

  @override
  Future<AuthUserProfile> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) {
        throw const AuthFailure('Account created but profile was unavailable.');
      }
      final trimmedName = name.trim();
      if (trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
        await user.reload();
      }
      final refreshed = _auth.currentUser ?? user;
      return _fromFirebaseUser(refreshed, fallbackName: trimmedName);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e));
    } catch (_) {
      throw const AuthFailure('Unable to create account right now.');
    }
  }

  @override
  Future<AuthUserProfile> signInWithGoogle() async {
    try {
      if (!_googleInitialized) {
        await GoogleSignIn.instance.initialize();
        _googleInitialized = true;
      }
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthFailure(
          'Google Sign-In did not return an ID token. Check Firebase OAuth setup.',
        );
      }
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCred = await _auth.signInWithCredential(credential);
      final user = userCred.user;
      if (user == null) {
        throw const AuthFailure('Could not complete Google Sign-In.');
      }
      return _fromFirebaseUser(
        user,
        fallbackName: account.displayName ?? account.email.split('@').first,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthFailure('Google Sign-In was canceled.');
      }
      throw AuthFailure(
        e.description ?? 'Google Sign-In is not configured for this build yet.',
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e));
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw const AuthFailure('Google Sign-In failed. Please try again.');
    }
  }

  @override
  Future<AuthUserProfile> continueAsGuest() async {
    try {
      final cred = await _auth.signInAnonymously();
      final user = cred.user;
      if (user != null) {
        return AuthUserProfile(
          uid: user.uid,
          name: 'Guest Traveler',
          email: 'Exploring India',
          isGuest: true,
        );
      }
    } catch (_) {}
    return const AuthUserProfile(
      uid: null,
      name: 'Guest Traveler',
      email: 'Exploring India',
      isGuest: true,
    );
  }

  @override
  Future<void> signOut() async {
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    await _auth.signOut();
  }

  AuthUserProfile _fromFirebaseUser(User user, {String? fallbackName}) {
    final email = user.email ?? 'Exploring India';
    final display = (user.displayName ?? '').trim();
    final derivedPrefix = email.contains('@') ? email.split('@').first : 'Traveler';
    final capitalized = derivedPrefix.isEmpty
        ? 'Traveler'
        : derivedPrefix[0].toUpperCase() + derivedPrefix.substring(1);
    final resolvedName = user.isAnonymous
        ? 'Guest Traveler'
        : display.isNotEmpty
            ? display
            : (fallbackName != null && fallbackName.isNotEmpty
                ? fallbackName
                : capitalized);

    return AuthUserProfile(
      uid: user.uid,
      name: resolvedName,
      email: user.isAnonymous ? 'Exploring India' : email,
      isGuest: user.isAnonymous,
    );
  }

  String _mapFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Please choose a stronger password (at least 6 characters).';
      case 'network-request-failed':
        return 'Network unavailable. Check your internet connection.';
      case 'operation-not-allowed':
        return 'Enable Email/Password sign-in in Firebase Console first.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}

class MockAuthService implements AuthService {
  AuthUserProfile? _current;

  @override
  AuthUserProfile? get currentUser => _current;

  @override
  Future<AuthUserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final cleaned = email.trim();
    final prefix = cleaned.contains('@') ? cleaned.split('@').first : 'Traveler';
    final display = prefix.isEmpty
        ? 'Traveler'
        : prefix[0].toUpperCase() + prefix.substring(1);
    _current = AuthUserProfile(
      uid: null,
      name: display,
      email: cleaned,
      isGuest: false,
    );
    return _current!;
  }

  @override
  Future<AuthUserProfile> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    _current = AuthUserProfile(
      uid: null,
      name: name.trim(),
      email: email.trim(),
      isGuest: false,
    );
    return _current!;
  }

  @override
  Future<AuthUserProfile> signInWithGoogle() async {
    _current = const AuthUserProfile(
      uid: null,
      name: 'Aditi Sharma',
      email: 'aditi.sharma@smarttrip.in',
      isGuest: false,
    );
    return _current!;
  }

  @override
  Future<AuthUserProfile> continueAsGuest() async {
    _current = const AuthUserProfile(
      uid: null,
      name: 'Guest Traveler',
      email: 'Exploring India',
      isGuest: true,
    );
    return _current!;
  }

  @override
  Future<void> signOut() async {
    _current = null;
  }
}
