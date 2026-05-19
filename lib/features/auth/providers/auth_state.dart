import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_auth_service.dart';
import '../../../core/providers/firebase_auth_provider.dart';

final authServiceProvider = Provider<FirebaseAuthService>((ref) => FirebaseAuthService());

// Compatibility providers that wrap the Firebase auth state
final authStateProvider = Provider<AuthState?>((ref) {
  final firebaseAuth = ref.watch(firebaseAuthProvider);
  if (firebaseAuth.user != null) {
    return AuthState(
      session: Session(user: firebaseAuth.user!),
    );
  }
  return null;
});

final userProfileProvider = Provider<Map<String, dynamic>?>((ref) {
  final firebaseAuth = ref.watch(firebaseAuthProvider);
  if (firebaseAuth.user == null) return null;
  
  final user = firebaseAuth.user!;
  return {
    'id': user.id,
    'email': user.email,
    'full_name': user.name,
    'phone': user.phone,
    'address': user.address,
    'role': user.role,
  };
});

// Compatibility classes
class AuthState {
  final Session? session;
  AuthState({this.session});
}

class Session {
  final AppUser user;
  Session({required this.user});
}


