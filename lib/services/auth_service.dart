// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Exposes the stream of authentication state changes from Firebase.
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  /// Provides the currently logged-in user object.
  User? get currentUser => _firebaseAuth.currentUser;

  /// 1. GOOGLE SIGN-IN METHOD
  Future<void> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // The user canceled the sign-in process.
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user != null) {
        // If this is the user's first time signing in, create their document in Firestore.
        if (userCredential.additionalUserInfo?.isNewUser == true) {
          await _createFirestoreUser(user, user.displayName ?? 'Chirp User');
        }
      }
    } catch (e) {
      // Re-throw the exception to be caught by the UI if needed
      throw Exception('An error occurred during Google sign-in: $e');
    }
  }

  /// 2. EMAIL & PASSWORD SIGN-UP METHOD
  Future<void> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final User? user = userCredential.user;

      if (user != null) {
        // After creating the user, also create their document in Firestore.
        await _createFirestoreUser(user, username);
      }
    } catch (e) {
      // Re-throw the exception so the UI can display the message from Firebase
      throw Exception(e);
    }
  }

  /// 3. EMAIL & PASSWORD LOGIN METHOD
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      // Re-throw the exception so the UI can display the message from Firebase
      throw Exception(e);
    }
  }

  /// 4. SIGN-OUT METHOD
  Future<void> signOut() async {
    try {
      // It's safe to call both, even if the user only used one method.
      await _googleSignIn.signOut();
      await _firebaseAuth.signOut();
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  /// PRIVATE HELPER FUNCTION to create a user document in Firestore.
  /// This prevents code duplication between Google Sign-In and Email Sign-Up.
  Future<void> _createFirestoreUser(User user, String displayName) async {
    await _firestore.collection('users').doc(user.uid).set({
      'displayName': displayName,
      'email': user.email ?? '',
      'photoURL': user.photoURL ?? '', // Will be empty for email sign-up initially
      'uid': user.uid,
      'bio': 'No bio yet.',
      'followers': [],
      'following': [],
      'joinedAt': FieldValue.serverTimestamp(), // Records when the user joined
    });
  }
}
