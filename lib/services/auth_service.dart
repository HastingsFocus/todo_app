import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Use GoogleSignIn with basic scopes (works with google_sign_in v6.x)
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/userinfo.profile',
    ],
  );

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<User?> signUp(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  Future<User?> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  /// Simple Google Sign-In flow for native mobile
  Future<User?> signInWithGoogle() async {
    try {
      // Try silent sign-in first (returns null if not previously signed in)
      GoogleSignInAccount? googleUser = await _googleSignIn.signInSilently();

      // If no silent sign-in, start interactive sign-in
      googleUser ??= await _googleSignIn.signIn();

      // If user canceled the flow, googleUser will be null
      if (googleUser == null) return null;

      // Obtain auth details (idToken / accessToken)
      final googleAuth = await googleUser.authentication;

      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      if (idToken == null && accessToken == null) {
        throw FirebaseAuthException(
          code: 'ERROR_MISSING_GOOGLE_TOKENS',
          message: 'Google sign in failed - no tokens returned.',
        );
      }

      // Create Firebase credential and sign in
      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: accessToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      return userCredential.user;
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      // You can wrap this into a custom exception or return null; rethrow keeps original behavior
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    // Sign out from Firebase
    await _auth.signOut();

    // Also sign out from Google
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // ignore google sign-out errors
    }
  }
}
