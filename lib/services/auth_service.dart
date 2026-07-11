import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Result returned by [AuthService.signInWithGoogle].
class GoogleSignInResult {
  final User user;
  final bool isNewUser;

  const GoogleSignInResult({required this.user, required this.isNewUser});
}

/// Authentication service for Ryan International School ERP Student App.
///
/// Handles Firebase Google Sign-In and the corresponding Firestore
/// user document creation / update.
///
/// All Firebase Auth and Firestore logic lives here — the UI stays clean.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── Current user ────────────────────────────────────────────────────────────

  /// Returns the currently signed-in Firebase user, or null.
  User? get currentUser => _auth.currentUser;

  /// Stream of auth-state changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Google Sign-In ──────────────────────────────────────────────────────────

  /// Triggers the Google Sign-In flow, authenticates with Firebase, then
  /// creates or updates the Firestore user document.
  ///
  /// Returns a [GoogleSignInResult] on success.
  /// Returns `null` if the user cancelled the sign-in.
  /// Throws a [FirebaseAuthException] or [Exception] on failure.
  Future<GoogleSignInResult?> signInWithGoogle() async {
    try {
      UserCredential userCredential;

      if (kIsWeb) {
        print('[AuthService] Web platform detected. Using Firebase Auth signInWithPopup...');
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        
        // This opens a browser popup to sign in, which is fully managed by Firebase
        userCredential = await _auth.signInWithPopup(googleProvider);
        print('[AuthService] Step 1 & 2 Completed via Web Popup.');
      } else {
        print('[AuthService] Mobile/Native platform detected. Using google_sign_in package...');
        print('[AuthService] Step 1: Initiating Google account picker...');
        final GoogleSignInAccount? googleAccount = await _googleSignIn.signIn();

        if (googleAccount == null) {
          print('[AuthService] Step 1 Cancelled: User dismissed Google account picker.');
          return null;
        }
        print('[AuthService] Step 1 Completed: Selected Google account: ${googleAccount.email}');

        print('[AuthService] Step 2: Retrieving Google authentication credentials...');
        final GoogleSignInAuthentication googleAuth =
            await googleAccount.authentication;
        print('[AuthService] Step 2 Completed: Tokens retrieved (accessToken: ${googleAuth.accessToken != null ? "present" : "null"}, idToken: ${googleAuth.idToken != null ? "present" : "null"})');

        print('[AuthService] Step 3: Exchange Google credentials with Firebase Authentication...');
        final OAuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        userCredential = await _auth.signInWithCredential(credential);
      }

      final User? user = userCredential.user;
      if (user == null) {
        throw FirebaseAuthException(
          code: 'null-user',
          message: 'Firebase Authentication returned a null user after sign-in.',
        );
      }
      final bool isNewUser = userCredential.additionalUserInfo?.isNewUser ?? false;
      print('[AuthService] Step 3 Completed: Firebase Auth successful. uid: ${user.uid}, email: ${user.email}, isNewUser: $isNewUser');
      print('[AuthService] Verification: FirebaseAuth.instance.currentUser is ${FirebaseAuth.instance.currentUser != null ? "NOT null" : "NULL"}');

      print('[AuthService] Step 4: Creating/updating Firestore user document...');
      await _createOrUpdateUserDocument(user, isNewUser);
      print('[AuthService] Step 4 Completed: Firestore document created/updated.');

      print('[AuthService] Authentication flow finished successfully!');
      return GoogleSignInResult(user: user, isNewUser: isNewUser);
    } catch (e, stackTrace) {
      print('[AuthService] ERROR during signInWithGoogle: $e');
      print(stackTrace);
      rethrow;
    }
  }

  // ── Firestore user document ─────────────────────────────────────────────────

  /// Creates a new document under `users/{uid}` for first-time users,
  /// or updates the `lastLogin` timestamp for returning users.
  Future<void> _createOrUpdateUserDocument(
    User user,
    bool isNewUser,
  ) async {
    try {
      final DocumentReference<Map<String, dynamic>> docRef =
          _firestore.collection('users').doc(user.uid);

      print('[AuthService] Firestore: Checking if document users/${user.uid} exists...');
      final DocumentSnapshot<Map<String, dynamic>> snapshot =
          await docRef.get();

      if (!snapshot.exists || isNewUser) {
        print('[AuthService] Firestore: Document does not exist or user is marked as new. Creating new user document...');
        await docRef.set({
          'uid': user.uid,
          'name': user.displayName ?? '',
          'email': user.email ?? '',
          'photoUrl': user.photoURL ?? '',
          'role': 'student',
          'isVerified': false,
          'createdAt': FieldValue.serverTimestamp(),
          'lastLogin': FieldValue.serverTimestamp(),
        });
        print('[AuthService] Firestore: Created document users/${user.uid} successfully.');
      } else {
        print('[AuthService] Firestore: Document exists. Updating lastLogin for users/${user.uid}...');
        await docRef.update({
          'lastLogin': FieldValue.serverTimestamp(),
        });
        print('[AuthService] Firestore: Updated users/${user.uid} successfully.');
      }
    } catch (e, stackTrace) {
      print('[AuthService] Firestore ERROR during _createOrUpdateUserDocument: $e');
      print(stackTrace);
      rethrow;
    }
  }

  // ── Sign Out ────────────────────────────────────────────────────────────────

  /// Signs the user out of both Firebase and Google, handling platform-specific constraints.
  Future<void> signOut() async {
    if (kIsWeb) {
      // On Web, Google Sign-In is managed by Firebase popup, so we only sign out from Firebase
      // to avoid client ID configuration assertions.
      await _auth.signOut();
    } else {
      // On mobile (Android/iOS), sign out from both Firebase and Google Sign-In.
      try {
        await Future.wait([
          _auth.signOut(),
          _googleSignIn.signOut(),
        ]);
      } catch (e) {
        // Fallback: ensure Firebase sign out succeeds even if Google Sign-In fails.
        await _auth.signOut();
        rethrow;
      }
    }
  }
}
