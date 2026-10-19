import 'dart:async';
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

        // Trigger Google Sign In flow
        final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

        if (googleUser == null) {
          // User canceled Google account selection
          return null;
        }

        // Save real Google profile data directly to SharedPreferences FIRST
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

          // Non-blocking background save of user profile
          if (userCredential.user != null) {
            _saveUserDataToFirestore(userCredential.user!);
          }

          return userCredential;
        } catch (firebaseErr) {
          debugPrint('Firebase Auth integration notice: $firebaseErr');
          // Real profile data is already saved in SPHelper!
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
      await SPHelper.clearSession();
    }
  }

  /// Check if the given User UID is an Admin in Firestore `admins` collection
  Future<bool> checkIsAdmin(String uid) async {
    if (uid.isEmpty) return false;
    try {
      final doc = await _firestore.collection('admins').doc(uid).get();
      if (doc.exists) {
        return true;
      }

      // If admins collection is empty, auto-register current user as admin for quick setup
      final countSnap = await _firestore.collection('admins').limit(1).get();
      if (countSnap.docs.isEmpty) {
        await addAdminUser(uid, currentUser?.email ?? 'admin@linkora.com');
        return true;
      }
    } catch (e) {
      debugPrint('Admin check notice: $e');
    }
    return false;
  }

  /// Add a User UID to the `admins` collection in Firestore
  Future<void> addAdminUser(String uid, String email) async {
    try {
      await _firestore.collection('admins').doc(uid).set({
        'uid': uid,
        'email': email,
        'role': 'admin',
        'addedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error adding admin: $e');
    }
  }

  /// Non-blocking Save User Details to Firestore & SharedPreferences
  void _saveUserDataToFirestore(User user) async {
    final name = user.displayName ?? (user.email?.split('@').first ?? 'Linkora User');
    final email = user.email ?? '';
    final imageUrl = user.photoURL ?? '';

    // 1. Immediately save to SharedPreferences (Instant local persistence)
    await SPHelper.saveUserProfile(
      uid: user.uid,
      name: name,
      email: email,
      imageUrl: imageUrl,
    );
    await SPHelper.setIsFirstTime(false);

    // Auto-check or seed admin user
    await checkIsAdmin(user.uid);

    // 2. Non-blocking Firestore save (doesn't stall UI if Firestore API is disabled)
    try {
      final userRef = _firestore.collection('users').doc(user.uid);
      final userData = {
        'uid': user.uid,
        'name': name,
        'email': email,
        'userImage': imageUrl,
        'lastLogin': FieldValue.serverTimestamp(),
      };

      userRef.set(userData, SetOptions(merge: true)).catchError((err) {
        debugPrint('Non-blocking Firestore sync notice: $err');
      });
    } catch (e) {
      debugPrint('Non-blocking Firestore catch: $e');
    }
  }
}
