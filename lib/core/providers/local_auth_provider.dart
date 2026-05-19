import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'mock_data.dart';

// Local authentication state
class LocalAuthState {
  final MockUser? user;
  final bool isLoading;
  final String? error;

  LocalAuthState({
    this.user,
    this.isLoading = false,
    this.error,
  });

  LocalAuthState copyWith({
    MockUser? Function()? user,
    bool? isLoading,
    String? Function()? error,
  }) {
    return LocalAuthState(
      user: user != null ? user() : this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error != null ? error() : this.error,
    );
  }
}

class LocalAuthNotifier extends Notifier<LocalAuthState> {
  @override
  LocalAuthState build() => LocalAuthState();

  // Mock login with any email and password "1234"
  Future<bool> login(String email, String password) async {
    // Simple mock validation
    if (email.isEmpty || password.isEmpty) {
      state = state.copyWith(
        error: () => 'Email and password are required',
      );
      return false;
    }

    // Mock password check
    if (password != '1234') {
      state = state.copyWith(
        error: () => 'Invalid credentials',
      );
      return false;
    }

    state = state.copyWith(isLoading: true, error: () => null);

    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 500));

    final user = MockDataRepository.getUserByEmail(email);

    if (user != null) {
      state = LocalAuthState(user: user);
      return true;
    } else {
      state = state.copyWith(
        isLoading: false,
        error: () => 'User not found',
      );
      return false;
    }
  }

  // Mock signup
  Future<bool> signup({
    required String email,
    required String name,
    required String password,
    required String phone,
    required String address,
    required String cnic,
  }) async {
    if (email.isEmpty || password.isEmpty) {
      state = state.copyWith(
        error: () => 'Email and password are required',
      );
      return false;
    }

    state = state.copyWith(isLoading: true, error: () => null);

    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 500));

    // Check if user already exists
    if (MockDataRepository.getUserByEmail(email) != null) {
      state = state.copyWith(
        isLoading: false,
        error: () => 'User already exists',
      );
      return false;
    }

    // Create new user - in real app would send to backend
    final newUser = MockUser(
      id: 'citizen_${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      name: name,
      role: 'citizen',
      phone: phone,
      address: address,
    );

    MockDataRepository.addUser(newUser);
    state = LocalAuthState(user: newUser);
    return true;
  }

  // Mock logout
  Future<void> logout() async {
    state = LocalAuthState();
  }

  // Check if user is authenticated
  bool get isAuthenticated => state.user != null;

  // Get current user
  MockUser? get currentUser => state.user;
}

// Provider for local auth state
final localAuthProvider =
    NotifierProvider<LocalAuthNotifier, LocalAuthState>(
  LocalAuthNotifier.new,
);

// Provider for current user
final currentUserProvider = Provider<MockUser?>((ref) {
  final authState = ref.watch(localAuthProvider);
  return authState.user;
});

// Provider for user role
final userRoleProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.role;
});

// Provider for categories
final categoriesProvider = Provider<List<MockCategory>>((ref) {
  return MockDataRepository.getCategories();
});

// Provider for all complaints
final allComplaintsProvider = Provider<List<MockComplaint>>((ref) {
  return MockDataRepository.getComplaints();
});

// Provider for citizen complaints
final citizenComplaintsProvider = Provider<List<MockComplaint>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return MockDataRepository.getCitizenComplaints(user.id);
});

// Provider for department complaints
final departmentComplaintsProvider = Provider<List<MockComplaint>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  return MockDataRepository.getDepartmentComplaints(user.id);
});

// Provider for all departments
final departmentsProvider = Provider<List<MockUser>>((ref) {
  return MockDataRepository.getDepartments();
});

// Provider for all citizens
final citizensProvider = Provider<List<MockUser>>((ref) {
  return MockDataRepository.getCitizens();
});

// Provider for specific complaint
final complaintDetailProvider = Provider.family<MockComplaint?, String>((ref, id) {
  return MockDataRepository.getComplaint(id);
});
