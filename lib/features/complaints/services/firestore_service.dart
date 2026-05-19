import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // COMPLAINTS
  
  // Get all complaints
  Stream<List<Map<String, dynamic>>> getAllComplaints() {
    return _firestore
        .collection('complaints')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }

  // Get complaints by status
  Stream<List<Map<String, dynamic>>> getComplaintsByStatus(String status) {
    return _firestore
        .collection('complaints')
        .where('status', isEqualTo: status)
        .snapshots()
        .map((snapshot) {
      final complaints = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
      // Sort client-side to avoid needing a composite index
      complaints.sort((a, b) => (b['createdAt'] as Timestamp).compareTo(a['createdAt'] as Timestamp));
      return complaints;
    });
  }

  // Get citizen complaints
  Stream<List<Map<String, dynamic>>> getCitizenComplaints(String citizenId) {
    return _firestore
        .collection('complaints')
        .where('citizenId', isEqualTo: citizenId)
        .snapshots()
        .map((snapshot) {
      final complaints = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
      // Sort client-side to avoid needing a composite index
      complaints.sort((a, b) => (b['createdAt'] as Timestamp).compareTo(a['createdAt'] as Timestamp));
      return complaints;
    });
  }

  // Get department complaints
  Stream<List<Map<String, dynamic>>> getDepartmentComplaints(String departmentId) {
    return _firestore
        .collection('complaints')
        .where('departmentId', isEqualTo: departmentId)
        .snapshots()
        .map((snapshot) {
      final complaints = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
      // Sort client-side to avoid needing a composite index
      complaints.sort((a, b) => (b['createdAt'] as Timestamp).compareTo(a['createdAt'] as Timestamp));
      return complaints;
    });
  }

  // Create complaint
  Future<String> createComplaint({
    required String citizenId,
    required String title,
    required String description,
    required String category,
    required String departmentId,
    required String location,
    required double latitude,
    required double longitude,
    List<String>? attachments,
  }) async {
    try {
      final docRef = await _firestore.collection('complaints').add({
        'citizenId': citizenId,
        'title': title,
        'description': description,
        'category': category,
        'departmentId': departmentId,
        'location': location,
        'latitude': latitude,
        'longitude': longitude,
        'attachments': attachments ?? [],
        'status': 'pending',
        'priority': 'normal',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  // Update complaint status
  Future<void> updateComplaintStatus(String complaintId, String status) async {
    try {
      await _firestore.collection('complaints').doc(complaintId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Add comment to complaint
  Future<void> addComplaintComment({
    required String complaintId,
    required String userId,
    required String comment,
  }) async {
    try {
      await _firestore
          .collection('complaints')
          .doc(complaintId)
          .collection('comments')
          .add({
        'userId': userId,
        'comment': comment,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Get complaint comments
  Stream<List<Map<String, dynamic>>> getComplaintComments(String complaintId) {
    return _firestore
        .collection('complaints')
        .doc(complaintId)
        .collection('comments')
        .orderBy('createdAt')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }

  // CATEGORIES

  // Get all categories
  Stream<List<Map<String, dynamic>>> getCategories() {
    return _firestore
        .collection('categories')
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }

  // Create category
  Future<String> createCategory({
    required String name,
    required String description,
    required String icon,
  }) async {
    try {
      final docRef = await _firestore.collection('categories').add({
        'name': name,
        'description': description,
        'icon': icon,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  // Update category
  Future<void> updateCategory({
    required String categoryId,
    required String name,
    required String description,
    required String icon,
  }) async {
    try {
      await _firestore.collection('categories').doc(categoryId).update({
        'name': name,
        'description': description,
        'icon': icon,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Delete category
  Future<void> deleteCategory(String categoryId) async {
    try {
      await _firestore.collection('categories').doc(categoryId).delete();
    } catch (e) {
      rethrow;
    }
  }

  // USERS (DEPARTMENTS & CITIZENS)

  // Get all departments
  Stream<List<Map<String, dynamic>>> getDepartments() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'department')
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }

  // Get all citizens
  Stream<List<Map<String, dynamic>>> getCitizens() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'citizen')
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }

  // Get user by ID
  Future<Map<String, dynamic>?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return {'id': doc.id, ...doc.data()!};
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  // WARNINGS & BANS

  // Get user warnings
  Stream<List<Map<String, dynamic>>> getUserWarnings(String userId) {
    return _firestore
        .collection('warnings')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
    });
  }

  // Add warning
  Future<void> addWarning({
    required String userId,
    required String reason,
    required String issuedBy,
  }) async {
    try {
      await _firestore.collection('warnings').add({
        'userId': userId,
        'reason': reason,
        'issuedBy': issuedBy,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Get user ban status
  Future<bool> isUserBanned(String userId) async {
    try {
      final doc = await _firestore.collection('bans').doc(userId).get();
      return doc.exists;
    } catch (e) {
      rethrow;
    }
  }

  // Ban user
  Future<void> banUser({
    required String userId,
    required String reason,
  }) async {
    try {
      await _firestore.collection('bans').doc(userId).set({
        'userId': userId,
        'reason': reason,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Unban user
  Future<void> unbanUser(String userId) async {
    try {
      await _firestore.collection('bans').doc(userId).delete();
    } catch (e) {
      rethrow;
    }
  }

  // ANALYTICS

  // Get complaint statistics
  Future<Map<String, dynamic>> getComplaintStats() async {
    try {
      final snapshot = await _firestore.collection('complaints').get();
      final complaints = snapshot.docs;

      int pending = 0, inProgress = 0, resolved = 0, rejected = 0;

      for (var doc in complaints) {
        final status = doc.data()['status'] ?? 'pending';
        switch (status) {
          case 'pending':
            pending++;
            break;
          case 'in_progress':
            inProgress++;
            break;
          case 'resolved':
            resolved++;
            break;
          case 'rejected':
            rejected++;
            break;
        }
      }

      return {
        'total': complaints.length,
        'pending': pending,
        'inProgress': inProgress,
        'resolved': resolved,
        'rejected': rejected,
      };
    } catch (e) {
      rethrow;
    }
  }

  // Get complaints by category stats
  Future<Map<String, int>> getComplaintsByCategory() async {
    try {
      final snapshot = await _firestore.collection('complaints').get();
      final Map<String, int> categoryStats = {};

      for (var doc in snapshot.docs) {
        final category = doc.data()['category'] ?? 'Unknown';
        categoryStats[category] = (categoryStats[category] ?? 0) + 1;
      }

      return categoryStats;
    } catch (e) {
      rethrow;
    }
  }
}
