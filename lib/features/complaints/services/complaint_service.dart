import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firestore_service.dart';

final complaintProvider = Provider((ref) => ComplaintService(FirestoreService()));

class ComplaintService {
  final FirestoreService _firestoreService;

  ComplaintService(this._firestoreService);

  Future<void> createComplaint({
    required String title,
    required String description,
    required String deptId,
    required String catId,
    required String address,
    required String citizenId,
    required String citizenName,
    double? lat,
    double? lng,
  }) async {
    try {
      // Get category name from Firestore
      final categories = await _firestoreService.getCategories().first;
      final category = categories.firstWhere(
        (c) => c['id'] == catId,
        orElse: () => {'id': catId, 'name': 'Other'},
      );

      await _firestoreService.createComplaint(
        citizenId: citizenId,
        title: title,
        description: description,
        category: category['name'] ?? 'Other',
        departmentId: deptId,
        location: address,
        latitude: lat ?? 0.0,
        longitude: lng ?? 0.0,
      );
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<Map<String, dynamic>>> getMyComplaints({required String citizenId}) {
    return _firestoreService.getCitizenComplaints(citizenId).map((complaints) {
      return complaints
          .map((c) => {
                'id': c['id'],
                'title': c['title'],
                'description': c['description'],
                'citizen_id': c['citizenId'],
                'department_id': c['departmentId'],
                'category_id': c['category'],
                'status': c['status'],
                'address': c['location'],
                'created_at': c['createdAt'],
              })
          .toList();
    });
  }

  Stream<List<Map<String, dynamic>>> getDepartmentComplaints({required String departmentId}) {
    return _firestoreService.getDepartmentComplaints(departmentId).map((complaints) {
      return complaints
          .map((c) => {
                'id': c['id'],
                'title': c['title'],
                'description': c['description'],
                'citizen_id': c['citizenId'],
                'department_id': c['departmentId'],
                'category_id': c['category'],
                'status': c['status'],
                'address': c['location'],
                'created_at': c['createdAt'],
              })
          .toList();
    });
  }

  // Admin View All
  Stream<List<Map<String, dynamic>>> getAllComplaints() {
    return _firestoreService.getAllComplaints().map((complaints) {
      return complaints
          .map((c) => {
                'id': c['id'],
                'title': c['title'],
                'description': c['description'],
                'citizen_id': c['citizenId'],
                'department_id': c['departmentId'],
                'category_id': c['category'],
                'status': c['status'],
                'address': c['location'],
                'created_at': c['createdAt'],
              })
          .toList();
    });
  }

  // Get complaints by status
  Stream<List<Map<String, dynamic>>> getComplaintsByStatus(String status) {
    return _firestoreService.getComplaintsByStatus(status).map((complaints) {
      return complaints
          .map((c) => {
                'id': c['id'],
                'title': c['title'],
                'description': c['description'],
                'citizen_id': c['citizenId'],
                'department_id': c['departmentId'],
                'category_id': c['category'],
                'status': c['status'],
                'address': c['location'],
                'created_at': c['createdAt'],
              })
          .toList();
    });
  }

  // Update complaint status
  Future<void> updateComplaintStatus(String complaintId, String status) async {
    try {
      await _firestoreService.updateComplaintStatus(complaintId, status);
    } catch (e) {
      rethrow;
    }
  }

  // Add comment
  Future<void> addComment({
    required String complaintId,
    required String userId,
    required String comment,
  }) async {
    try {
      await _firestoreService.addComplaintComment(
        complaintId: complaintId,
        userId: userId,
        comment: comment,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Get comments
  Stream<List<Map<String, dynamic>>> getComments(String complaintId) {
    return _firestoreService.getComplaintComments(complaintId).map((comments) {
      return comments
          .map((c) => {
                'id': c['id'],
                'userId': c['userId'],
                'comment': c['comment'],
                'createdAt': c['createdAt'],
              })
          .toList();
    });
  }

  // Update complaint status
  Future<void> updateStatus(String complaintId, String newStatus) async {
    try {
      await _firestoreService.updateComplaintStatus(complaintId, newStatus);
    } catch (e) {
      rethrow;
    }
  }
}
