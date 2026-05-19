import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/providers/auth_state.dart';

class DepartmentsListScreen extends ConsumerWidget {
  const DepartmentsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Mock departments data
    final mockDepts = [
      {'id': 'dept1', 'full_name': 'Traffic Police', 'phone': '03001234567', 'address': 'Main Office', 'role': 'department'},
      {'id': 'dept2', 'full_name': 'City Hygiene', 'phone': '03009876543', 'address': 'Hygiene Office', 'role': 'department'},
    ];
    final stream = Stream.value(mockDepts);

    return Scaffold(
      appBar: AppBar(title: const Text('Departments')),
      // drawer: const AppDrawer(), // Removed to show Back button
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final depts = snapshot.data!;
          if (depts.isEmpty) {
            return const Center(child: Text('No departments found. Tap + to add one.'));
          }

          return ListView.builder(
            itemCount: depts.length,
            itemBuilder: (context, index) {
              final dept = depts[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                elevation: 2,
                child: ListTile(
                  leading: const CircleAvatar(
                    // backgroundColor: Colors.teal, // Use theme default or specific accent
                    child: Icon(Icons.business),
                  ),
                  title: Text(dept['full_name'] ?? 'No Name', style: const TextStyle(fontWeight: FontWeight.bold)),
                  // subtitle removed as requested
                  onTap: null, // Tap disabled, use View icon
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.visibility, color: Colors.blue),
                        tooltip: 'View Categories',
                        onPressed: () => context.push('/department-detail', extra: dept),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _confirmDelete(context, ref, dept['id'], dept['full_name']),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add-dept'),
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String deptId, String? name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Department?'),
        content: Text('Are you sure you want to delete "$name"? This specific user will be removed.'),
        actions: [
          TextButton(
            onPressed: () => ctx.pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              ctx.pop(); // Close dialog
              try {
                await ref.read(authServiceProvider).deleteDepartment(deptId);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Department deleted successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                   ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error deleting: $e')),
                  );
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
