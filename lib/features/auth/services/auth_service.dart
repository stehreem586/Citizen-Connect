import 'package:flutter/foundation.dart';

// Mock response classes for backward compatibility
class AuthResponse {
  final user;
  AuthResponse({this.user});
}

class User {
  final String id;
  final String email;
  final Map<String, dynamic>? userMetadata;
  
  User({
    required this.id,
    required this.email,
    this.userMetadata,
  });
}

class AuthService {
  // Mock sign in - just returns success
  Future<AuthResponse> signIn(String email, String password) async {
    await Future.delayed(Duration(milliseconds: 300));
    return AuthResponse(
      user: User(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        userMetadata: {'name': email.split('@')[0]},
      ),
    );
  }

  // Mock sign up
  Future<AuthResponse> signUpCitizen({
    required String email,
    required String password,
    required String name,
    required String cnic,
    required String phone,
    required String address,
  }) async {
    await Future.delayed(Duration(milliseconds: 300));
    return AuthResponse(
      user: User(
        id: 'citizen_${DateTime.now().millisecondsSinceEpoch}',
        email: email,
        userMetadata: {
          'name': name,
          'cnic': cnic,
          'phone': phone,
          'address': address,
          'role': 'citizen',
        },
      ),
    );
  }

  // Mock sign out
  Future<void> signOut() async {
    await Future.delayed(Duration(milliseconds: 300));
  }

  // Current user - always null because it's mock
  User? get currentUser => null;

  // Get user role - mock
  Future<String> getUserRole() async {
    return 'citizen';
  }

  // Create department - mock
  Future<void> createDepartment({
    required String email,
    required String password,
    required String name,
  }) async {
    await Future.delayed(Duration(milliseconds: 300));
  }

  // Delete department - mock
  Future<void> deleteDepartment(String userId) async {
    await Future.delayed(Duration(milliseconds: 300));
  }

  // Toggle ban - mock
  Future<void> toggleBan(String userId, bool isBanned) async {
    await Future.delayed(Duration(milliseconds: 300));
  }

  // Check if banned - mock
  Future<bool> isBanned() async {
    return false;
  }

  // Reset password - mock
  Future<void> resetPasswordForEmail(String email) async {
    await Future.delayed(Duration(milliseconds: 300));
  }

  // Update password - mock
  Future<void> updatePassword(String newPassword) async {
    await Future.delayed(Duration(milliseconds: 300));
  }
}
