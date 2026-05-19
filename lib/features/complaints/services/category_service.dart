import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firestore_service.dart';

final categoryService = Provider((ref) => CategoryService(FirestoreService()));

class CategoryService {
  final FirestoreService _firestoreService;

  CategoryService(this._firestoreService);

  // Return categories from Firestore
  Stream<List<Map<String, dynamic>>> getMyCategories() {
    return _firestoreService.getCategories().map((categories) {
      return categories
          .map((c) => {
                'id': c['id'],
                'name': c['name'],
                'description': c['description'],
              })
          .toList();
    });
  }

  // Get categories for a specific department
  Future<List<Map<String, dynamic>>> getCategoriesByDepartment(
      String deptId) async {
    try {
      final categories = await _firestoreService.getCategories().first;
      return categories
          .map((c) => {
                'id': c['id'],
                'name': c['name'],
                'description': c['description'],
              })
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addCategory({
    required String name,
    required String description,
    required String icon,
  }) async {
    try {
      await _firestoreService.createCategory(
        name: name,
        description: description,
        icon: icon,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<int> getMyCategoryCount() async {
    try {
      final categories = await _firestoreService.getCategories().first;
      return categories.length;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _firestoreService.deleteCategory(id);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateCategory({
    required String categoryId,
    required String name,
    required String description,
    required String icon,
  }) async {
    try {
      await _firestoreService.updateCategory(
        categoryId: categoryId,
        name: name,
        description: description,
        icon: icon,
      );
    } catch (e) {
      rethrow;
    }
  }
}
