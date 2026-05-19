import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseAuthService {
  final _firebaseAuth = firebase_auth.FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  // Get current user
  firebase_auth.User? get currentUser => _firebaseAuth.currentUser;

  // Stream of auth state changes
  Stream<firebase_auth.User?> get authStateChanges {
    return _firebaseAuth.authStateChanges();
  }

  // Sign up as Citizen
  Future<void> signUpCitizen({
    required String email,
    required String password,
    required String name,
    required String cnic,
    required String phone,
    required String address,
  }) async {
    try {
      // Create Firebase Auth user
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save user data to Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'id': userCredential.user!.uid,
        'email': email,
        'name': name,
        'cnic': cnic,
        'phone': phone,
        'address': address,
        'role': 'citizen',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Sign up as Department
  Future<void> signUpDepartment({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      // Create Firebase Auth user
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save department data to Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'id': userCredential.user!.uid,
        'email': email,
        'name': name,
        'phone': phone,
        'role': 'department',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Sign in
  Future<firebase_auth.UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  // Get user role from Firestore
  Future<String?> getUserRole(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.data()?['role'] as String?;
    } catch (e) {
      rethrow;
    }
  }

  // Get user data from Firestore
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.data();
    } catch (e) {
      rethrow;
    }
  }

  // Update user profile
  Future<void> updateUserProfile({
    required String uid,
    required String name,
    required String phone,
    String? address,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'name': name,
        'phone': phone,
        if (address != null) 'address': address,
      });
    } catch (e) {
      rethrow;
    }
  }

  // Create department (admin only)
  Future<void> createDepartment({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      await signUpDepartment(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Delete department (admin only)
  Future<void> deleteDepartment(String userId) async {
    try {
      // Delete from Firestore
      await _firestore.collection('users').doc(userId).delete();
    } catch (e) {
      rethrow;
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } catch (e) {
      rethrow;
    }
  }

  // Reset password for email (alias)
  Future<void> resetPasswordForEmail(String email) async {
    try {
      await resetPassword(email);
    } catch (e) {
      rethrow;
    }
  }

  // Toggle ban status for a user
  Future<void> toggleBan(String userId) async {
    try {
      final doc = await _firestore.collection('bans').doc(userId).get();
      if (doc.exists) {
        // User is banned, unban them
        await _firestore.collection('bans').doc(userId).delete();
      } else {
        // User is not banned, ban them
        await _firestore.collection('bans').doc(userId).set({
          'userId': userId,
          'bannedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      rethrow;
    }
  }
}
