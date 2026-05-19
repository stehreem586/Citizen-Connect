import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/auth/services/firebase_auth_service.dart';

final firebaseAuthServiceProvider = Provider<FirebaseAuthService>((ref) {
  return FirebaseAuthService();
});

// Auth state class
class AppUser {
  final String id;
  final String email;
  final String name;
  final String role;
  final String? phone;
  final String? address;
  final String? cnic;

  AppUser({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.phone,
    this.address,
    this.cnic,
  });

  factory AppUser.fromFirestore(Map<String, dynamic> data, String uid) {
    return AppUser(
      id: uid,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      role: data['role'] ?? 'citizen',
      phone: data['phone'],
      address: data['address'],
      cnic: data['cnic'],
    );
  }

  AppUser copyWith({
    String? id,
    String? email,
    String? name,
    String? role,
    String? phone,
    String? address,
    String? cnic,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      cnic: cnic ?? this.cnic,
    );
  }
}

class AuthState {
  final AppUser? user;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    AppUser? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  @override
  String toString() => 'AuthState(user: $user, isLoading: $isLoading, error: $error)';
}

// Firebase Auth provider
class FirebaseAuthNotifier extends Notifier<AuthState> {
  late final FirebaseAuthService _authService;

  @override
  AuthState build() {
    _authService = ref.watch(firebaseAuthServiceProvider);
    _init();
    return const AuthState();
  }

  void _init() {
    // Listen to Firebase auth state changes
    _authService.authStateChanges.listen((firebaseUser) async {
      if (firebaseUser != null) {
        // User is logged in, fetch their data from Firestore
        try {
          final userData = await _authService.getUserData(firebaseUser.uid);
          if (userData != null) {
            final appUser = AppUser.fromFirestore(userData, firebaseUser.uid);
            state = AuthState(user: appUser);
          }
        } catch (e) {
          state = AuthState(error: e.toString());
        }
      } else {
        // User is logged out
        state = AuthState();
      }
    });
  }

  // Sign in
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authService.signIn(email: email, password: password);
      // User data will be loaded by the auth state listener
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }

  // Sign up as citizen
  Future<void> signUpCitizen({
    required String email,
    required String password,
    required String name,
    required String cnic,
    required String phone,
    required String address,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authService.signUpCitizen(
        email: email,
        password: password,
        name: name,
        cnic: cnic,
        phone: phone,
        address: address,
      );
      // User data will be loaded by the auth state listener
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }

  // Sign up as department
  Future<void> signUpDepartment({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authService.signUpDepartment(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );
      // User data will be loaded by the auth state listener
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }

  // Sign out
  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    try {
      await _authService.signOut();
      state = AuthState();
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }

  // Update profile
  Future<void> updateProfile({
    required String name,
    required String phone,
    String? address,
  }) async {
    if (state.user == null) return;
    
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authService.updateUserProfile(
        uid: state.user!.id,
        name: name,
        phone: phone,
        address: address,
      );
      state = state.copyWith(
        user: state.user!.copyWith(
          name: name,
          phone: phone,
          address: address,
        ),
        isLoading: false,
      );
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _authService.resetPassword(email);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = AuthState(error: e.toString());
    }
  }

  // Create department (admin)
  Future<void> createDepartment({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    try {
      await _authService.createDepartment(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Delete department (admin)
  Future<void> deleteDepartment(String userId) async {
    try {
      await _authService.deleteDepartment(userId);
    } catch (e) {
      rethrow;
    }
  }
}

final firebaseAuthProvider = NotifierProvider<FirebaseAuthNotifier, AuthState>(() {
  return FirebaseAuthNotifier();
});

// Provider for current user
final currentUserProvider = Provider<AppUser?>((ref) {
  final authState = ref.watch(firebaseAuthProvider);
  return authState.user;
});

// Provider for user role
final userRoleProvider = Provider<String?>((ref) {
  final authState = ref.watch(firebaseAuthProvider);
  return authState.user?.role;
});
