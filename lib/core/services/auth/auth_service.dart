import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Sign In function
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      // Throw the error message to be displayed on the UI
      return Future.error(e.message ?? 'An unknown sign-in error occurred.');
    }
  }

  // Register function
  Future<User?> register({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } on FirebaseAuthException catch (e) {
      // Throw the error message to be displayed on the UI
      return Future.error(
        e.message ?? 'An unknown registration error occurred.',
      );
    }
  }

  // Password Reset function
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      // Throw the error to be caught by the UI
      return Future.error(e.message ?? 'An unknown reset error occurred.');
    }
  }

  // Sign Out function
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
