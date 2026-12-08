import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Sign in with email
  Future<UserModel?> signInWithEmail(String email, String password) async {
    try {
      debugPrint('Attempting to sign in with email: $email');

      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;

      if (user != null) {
        debugPrint('Sign in successful: ${user.uid}');
        return await _getUserData(user.uid);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException: ${e.code} - ${e.message}');
      String message = '';
      switch (e.code) {
        case 'user-not-found':
          message = 'No user found with this email. Please sign up first.';
          break;
        case 'wrong-password':
          message = 'Wrong password provided. Please try again.';
          break;
        case 'invalid-credential':
          message = 'Invalid email or password. Please try again.';
          break;
        case 'invalid-email':
          message = 'Invalid email address format.';
          break;
        case 'user-disabled':
          message = 'This user account has been disabled.';
          break;
        case 'too-many-requests':
          message = 'Too many failed attempts. Try again later.';
          break;
        case 'operation-not-allowed':
          message = 'Email/password sign-in is not enabled. Please contact support.';
          break;
        default:
          message = 'Sign in failed: ${e.message}';
      }
      throw Exception(message);
    } catch (e) {
      debugPrint('Unexpected sign-in error: $e');
      throw Exception('Sign in failed. Please try again.');
    }
  }

  // Register with email
  Future<UserModel?> registerWithEmail(String email, String password, String name) async {
    try {
      debugPrint('Attempting to register with email: $email');

      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      debugPrint('User created successfully: ${result.user?.uid}');
      User? user = result.user;

      if (user != null) {
        await user.updateDisplayName(name);

        UserModel newUser = UserModel(
          uid: user.uid,
          email: email,
          displayName: name,
          createdAt: DateTime.now(),
          lastActiveDate: DateTime.now(),
          role: 'student',
        );

        await _firestore.collection('users').doc(user.uid).set(newUser.toMap());
        debugPrint('User data saved to Firestore');
        return newUser;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException: ${e.code} - ${e.message}');
      String message = '';
      switch (e.code) {
        case 'email-already-in-use':
          message = 'Email already registered. Please sign in instead.';
          break;
        case 'invalid-email':
          message = 'Invalid email address format.';
          break;
        case 'weak-password':
          message = 'Password is too weak (minimum 6 characters).';
          break;
        case 'operation-not-allowed':
          message = 'Email/password sign-in is not enabled. Please enable it in Firebase Console.';
          break;
        default:
          message = 'Registration failed: ${e.message}';
      }
      throw Exception(message);
    } catch (e) {
      debugPrint('Unexpected registration error: $e');
      throw Exception('Registration failed. Please try again.');
    }
  }

  // Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'invalid-email':
          throw Exception('Invalid email address format.');
        case 'user-not-found':
          throw Exception('No account found with this email.');
        case 'too-many-requests':
          throw Exception('Too many requests. Please try again later.');
        default:
          throw Exception('Failed to send reset link: ${e.message}');
      }
    } catch (e) {
      throw Exception('Failed to send reset link. Please try again.');
    }
  }

  // Google Sign In
  Future<UserModel?> signInWithGoogle() async {
    try {
      debugPrint('Attempting Google Sign-In');
      UserCredential userCredential;

      if (kIsWeb) {
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');
        userCredential = await _auth.signInWithPopup(googleProvider);
      } else {
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          debugPrint('Google Sign-In cancelled by user');
          return null;
        }

        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        userCredential = await _auth.signInWithCredential(credential);
      }

      User? user = userCredential.user;
      debugPrint('Google Sign-In successful: ${user?.email}');

      if (user != null) {
        DocumentSnapshot userDoc = await _firestore.collection('users').doc(user.uid).get();

        if (!userDoc.exists) {
          UserModel newUser = UserModel(
            uid: user.uid,
            email: user.email ?? '',
            displayName: user.displayName,
            photoURL: user.photoURL,
            createdAt: DateTime.now(),
            lastActiveDate: DateTime.now(),
            role: 'student',
          );
          await _firestore.collection('users').doc(user.uid).set(newUser.toMap());
          return newUser;
        } else {
          return UserModel.fromMap(userDoc.data() as Map<String, dynamic>, user.uid);
        }
      }
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException: ${e.code} - ${e.message}');
      throw Exception('Google Sign-In failed: ${e.message}');
    } catch (e) {
      debugPrint('Unexpected Google Sign-In error: $e');
      throw Exception('Google Sign-In failed. Please try again.');
    }
  }

  // Get user data from Firestore
  Future<UserModel?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>, uid);
      }
      return null;
    } catch (e) {
      debugPrint('Get user data error: $e');
      return null;
    }
  }

  // Get user data (private method)
  Future<UserModel?> _getUserData(String uid) async {
    return await getUserData(uid);
  }

  // Sign out
  Future<void> signOut() async {
    debugPrint('Signing out');
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await _auth.signOut();
  }
}