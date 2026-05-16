import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream to track live auth state changes
  Stream<User?> get user {
    return _auth.authStateChanges();
  }

  // Sign Up User with dynamic role choice ('admin' or 'customer')
  Future<User?> signUpUser({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        // Store user details alongside their specific authorization role
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'name': name,
          'email': email,
          'phone': phone,
          'role': role, // Saves 'admin' or 'customer'
        });
      }
      return user;
    } catch (e) {
      print("Registration Error: $e");
      return null;
    }
  }

  // Sign In User and verify their matching panel role attributes
  Future<DocumentSnapshot?> signInUser({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (result.user != null) {
        return await _firestore.collection('users').doc(result.user!.uid).get();
      }
      return null;
    } catch (e) {
      print("Login Error: $e");
      return null;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}