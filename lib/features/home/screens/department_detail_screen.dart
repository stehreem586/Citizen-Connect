import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../complaints/services/category_service.dart';

class DepartmentDetailScreen extends ConsumerWidget {
  final Map<String, dynamic> department;

  const DepartmentDetailScreen({super.key, required this.department});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Fetch categories for this department
    final categoriesFuture = ref.read(categoryService).getCategoriesByDepartment(department['id']);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          department['full_name'] ?? 'Department Details',
          overflow: TextOverflow.ellipsis, // Handle long names
        ),
        backgroundColor: Colors.teal,
      ),
      body: Column(
        children: [
          // Department Info Card
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.teal,
                    child: Icon(Icons.business, size: 30, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    department['full_name'] ?? 'No Name',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis, // Handle long names
                    maxLines: 2, // Allow 2 lines for long names
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    department['username'] ?? 'No Email',
                    overflow: TextOverflow.ellipsis, // Handle long emails
                    textAlign: TextAlign.center,
                  ), // Username is email in this app
                  const SizedBox(height: 8),
                  Text('ID: ${department['id']}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          ),
          
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text('Managed Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          
          // Categories List
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: categoriesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final categories = snapshot.data ?? [];
                if (categories.isEmpty) {
                  return const Center(child: Text('No categories created by this department.'));
                }

                return ListView.builder(
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: const Icon(Icons.category, color: Colors.teal),
                      title: Text(
                        categories[index]['name'],
                        overflow: TextOverflow.ellipsis, // Handle long category names
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
