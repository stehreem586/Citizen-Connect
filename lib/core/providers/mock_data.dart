// Mock data for UI without database

class MockUser {
  final String id;
  final String email;
  final String name;
  final String role; // 'citizen', 'department', 'admin'
  final String? phone;
  final String? address;
  final String? departmentName;

  MockUser({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.phone,
    this.address,
    this.departmentName,
  });
}

class MockComplaint {
  final String id;
  final String title;
  final String description;
  final String citizenId;
  final String citizenName;
  final String departmentId;
  final String departmentName;
  final int categoryId;
  final String categoryName;
  final String address;
  final double? latitude;
  final double? longitude;
  final String status; // 'Pending', 'In Progress', 'Resolved'
  final DateTime createdAt;
  final String? response;

  MockComplaint({
    required this.id,
    required this.title,
    required this.description,
    required this.citizenId,
    required this.citizenName,
    required this.departmentId,
    required this.departmentName,
    required this.categoryId,
    required this.categoryName,
    required this.address,
    this.latitude,
    this.longitude,
    required this.status,
    required this.createdAt,
    this.response,
  });
}

class MockCategory {
  final int id;
  final String name;
  final String description;

  MockCategory({
    required this.id,
    required this.name,
    required this.description,
  });
}

class MockChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;

  MockChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

// Mock Data Repository
class MockDataRepository {
  static final List<MockUser> _mockUsers = [
    MockUser(
      id: 'citizen1',
      email: 'citizen@example.com',
      name: 'John Citizen',
      role: 'citizen',
      phone: '03001234567',
      address: '123 Main Street, Karachi',
    ),
    MockUser(
      id: 'dept1',
      email: 'traffic@example.com',
      name: 'Traffic Department',
      role: 'department',
      departmentName: 'Traffic Police',
    ),
    MockUser(
      id: 'dept2',
      email: 'hygiene@example.com',
      name: 'Hygiene Department',
      role: 'department',
      departmentName: 'City Hygiene',
    ),
    MockUser(
      id: 'admin1',
      email: 'admin@example.com',
      name: 'Admin User',
      role: 'admin',
    ),
    MockUser(
      id: 'admin2',
      email: 'admin@gmail.com',
      name: 'Admin Main',
      role: 'admin',
    ),
    MockUser(
      id: 'dept_sanitation',
      email: 'sanitation@gmail.com',
      name: 'Sanitation Department',
      role: 'department',
      departmentName: 'Sanitation Services',
    ),
  ];

  static final List<MockCategory> _mockCategories = [
    MockCategory(id: 1, name: 'Traffic', description: 'Traffic-related issues'),
    MockCategory(id: 2, name: 'Cleanliness', description: 'Cleanliness and waste'),
    MockCategory(
        id: 3, name: 'Infrastructure', description: 'Roads and infrastructure'),
    MockCategory(id: 4, name: 'Water', description: 'Water supply issues'),
    MockCategory(id: 5, name: 'Electricity', description: 'Electricity issues'),
  ];

  static final List<MockComplaint> _mockComplaints = [
    MockComplaint(
      id: 'c1',
      title: 'Pothole on Main Street',
      description: 'Large pothole affecting traffic',
      citizenId: 'citizen1',
      citizenName: 'John Citizen',
      departmentId: 'dept1',
      departmentName: 'Traffic Police',
      categoryId: 3,
      categoryName: 'Infrastructure',
      address: '123 Main Street, Karachi',
      latitude: 24.8607,
      longitude: 67.0011,
      status: 'In Progress',
      createdAt: DateTime.now().subtract(Duration(days: 5)),
      response: 'We are working on it.',
    ),
    MockComplaint(
      id: 'c2',
      title: 'Garbage Accumulation',
      description: 'Garbage not being collected regularly',
      citizenId: 'citizen1',
      citizenName: 'John Citizen',
      departmentId: 'dept2',
      departmentName: 'City Hygiene',
      categoryId: 2,
      categoryName: 'Cleanliness',
      address: 'Park Road, Karachi',
      status: 'Pending',
      createdAt: DateTime.now().subtract(Duration(days: 2)),
    ),
    MockComplaint(
      id: 'c3',
      title: 'Broken Traffic Light',
      description: 'Traffic light not working at intersection',
      citizenId: 'citizen1',
      citizenName: 'John Citizen',
      departmentId: 'dept1',
      departmentName: 'Traffic Police',
      categoryId: 1,
      categoryName: 'Traffic',
      address: 'Beach Road, Karachi',
      latitude: 24.7706,
      longitude: 67.0234,
      status: 'Resolved',
      createdAt: DateTime.now().subtract(Duration(days: 10)),
      response: 'Issue has been resolved.',
    ),
  ];

  static List<MockCategory> getCategories() => _mockCategories;

  static List<MockComplaint> getComplaints() => _mockComplaints;

  static MockComplaint? getComplaint(String id) {
    try {
      return _mockComplaints.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<MockComplaint> getCitizenComplaints(String citizenId) {
    return _mockComplaints
        .where((c) => c.citizenId == citizenId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static List<MockComplaint> getDepartmentComplaints(String departmentId) {
    return _mockComplaints
        .where((c) => c.departmentId == departmentId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static void addComplaint(MockComplaint complaint) {
    _mockComplaints.add(complaint);
  }

  static void updateComplaint(MockComplaint complaint) {
    final index = _mockComplaints.indexWhere((c) => c.id == complaint.id);
    if (index != -1) {
      _mockComplaints[index] = complaint;
    }
  }

  static MockUser? getUserByEmail(String email) {
    try {
      return _mockUsers.firstWhere((u) => u.email == email);
    } catch (e) {
      return null;
    }
  }

  static MockUser? getUser(String id) {
    try {
      return _mockUsers.firstWhere((u) => u.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<MockUser> getDepartments() {
    return _mockUsers.where((u) => u.role == 'department').toList();
  }

  static List<MockUser> getCitizens() {
    return _mockUsers.where((u) => u.role == 'citizen').toList();
  }

  static void addUser(MockUser user) {
    _mockUsers.add(user);
  }

  // Feedback + Warnings Mock Repositories
  static final List<Map<String, dynamic>> _mockFeedback = [];

  static List<Map<String, dynamic>> getFeedbackForComplaint(String complaintId) {
    return _mockFeedback.where((f) => f['complaint_uid'] == complaintId).toList();
  }

  static void addFeedback(Map<String, dynamic> feedback) {
    _mockFeedback.add(feedback);
  }

  static final List<Map<String, dynamic>> _mockWarnings = [];

  static List<Map<String, dynamic>> getWarningsForDepartment(String departmentId) {
    return _mockWarnings.where((w) => w['department_id'] == departmentId).toList();
  }

  static void addWarning(Map<String, dynamic> warning) {
    _mockWarnings.add(warning);
  }

  static void markWarningRead(int warningId) {
    final index = _mockWarnings.indexWhere((w) => w['id'] == warningId);
    if (index >= 0) {
      _mockWarnings[index] = {
        ..._mockWarnings[index],
        'is_read': true,
      };
    }
  }
}
