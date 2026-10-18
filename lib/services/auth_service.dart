import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../common/sp_helper.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream of Auth Status
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Sign in with Google / Gmail
  Future<UserCredential?> signInWithGoogle({String? serverClientId}) async {
    try {
      if (kIsWeb) {
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        return await _auth.signInWithPopup(googleProvider);
      } else {
        final GoogleSignIn googleSignIn = GoogleSignIn(
          serverClientId: serverClientId,
        );

        // Disconnect previous session to force fresh account picker
        try {
          await googleSignIn.signOut();
        } catch (_) {}

        // Trigger Google Sign In flow
        final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

        if (googleUser == null) {
          // User canceled Google account selection
          return null;
        }

        // Save Google profile directly to SharedPreferences
        final name = googleUser.displayName ?? googleUser.email.split('@').first;
        final email = googleUser.email;
        final imageUrl = googleUser.photoUrl ?? '';

        await SPHelper.saveUserProfile(
          uid: googleUser.id,
          name: name,
          email: email,
          imageUrl: imageUrl,
        );
        await SPHelper.setIsFirstTime(false);

        try {
          // Obtain auth details from request
          final GoogleSignInAuthentication googleAuth =
              await googleUser.authentication;

          // Create OAuth credential
          final OAuthCredential credential = GoogleAuthProvider.credential(
            accessToken: googleAuth.accessToken,
            idToken: googleAuth.idToken,
          );

          // Sign in to Firebase with Google user credential
          final UserCredential userCredential =
              await _auth.signInWithCredential(credential);

          // Save/update user profile details in Firestore
          if (userCredential.user != null) {
            await _saveUserDataToFirestore(userCredential.user!);
          }

          return userCredential;
        } catch (firebaseErr) {
          debugPrint('Firebase Auth credential integration notice: $firebaseErr');
          // Profile data successfully saved in SPHelper!
          return null;
        }
      }
    } catch (e) {
      debugPrint('Error signing in with Google: $e');
      rethrow;
    }
  }

  /// Sign In with Email and Password
  Future<UserCredential?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      final UserCredential userCredential =
          await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } catch (e) {
      debugPrint('Error signing in with email/password: $e');
      rethrow;
    }
  }

  /// Sign Out
  Future<void> signOut() async {
    try {
      await GoogleSignIn().signOut();
      await _auth.signOut();
      await SPHelper.clearSession();
    } catch (e) {
      debugPrint('Error signing out: $e');
    }
  }

  /// Save User Details to Firestore & SharedPreferences
  Future<void> _saveUserDataToFirestore(User user) async {
    final name = user.displayName ?? (user.email?.split('@').first ?? 'Linkora User');
    final email = user.email ?? '';
    final imageUrl = user.photoURL ?? '';

    final userRef = _firestore.collection('users').doc(user.uid);

    final userData = {
      'uid': user.uid,
      'name': name,
      'email': email,
      'userImage': imageUrl,
      'lastLogin': FieldValue.serverTimestamp(),
    };

    await userRef.set(userData, SetOptions(merge: true));

    // Save profile data into SharedPreferences
    await SPHelper.saveUserProfile(
      uid: user.uid,
      name: name,
      email: email,
      imageUrl: imageUrl,
    );
    await SPHelper.setIsFirstTime(false);
  }
}
