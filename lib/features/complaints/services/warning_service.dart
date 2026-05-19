import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firestore_service.dart';

final warningProvider = Provider((ref) => WarningService(FirestoreService()));

class WarningService {
  final FirestoreService _firestoreService;

  WarningService(this._firestoreService);

  /// Admin sends a warning to a department
  Future<void> sendWarning({
    required String departmentId,
    required String? complaintId,
    required String message,
  }) async {
    try {
      await _firestoreService.addWarning(
        userId: departmentId,
        reason: message,
        issuedBy: 'admin',
      );
    } catch (e) {
      rethrow;
    }
  }

  /// Department gets their own warnings
  Stream<List<Map<String, dynamic>>> getDepartmentWarnings(String departmentId) {
    return _firestoreService.getUserWarnings(departmentId);
  }

  /// Mark a warning as read
  Future<void> markAsRead(String warningId) async {
    // This could be implemented if needed with an update to Firestore
    try {
      // Placeholder - can be extended to update a 'read' field in Firestore
      await Future.delayed(Duration(milliseconds: 300));
    } catch (e) {
      rethrow;
    }
  }

  /// Ban a user
  Future<void> banUser({
    required String userId,
    required String reason,
  }) async {
    try {
      await _firestoreService.banUser(userId: userId, reason: reason);
    } catch (e) {
      rethrow;
    }
  }

  /// Unban a user
  Future<void> unbanUser(String userId) async {
    try {
      await _firestoreService.unbanUser(userId);
    } catch (e) {
      rethrow;
    }
  }

  /// Check if user is banned
  Future<bool> isUserBanned(String userId) async {
    try {
      return await _firestoreService.isUserBanned(userId);
    } catch (e) {
      rethrow;
    }
  }
}
