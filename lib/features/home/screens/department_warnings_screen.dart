import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/firebase_auth_provider.dart';
import '../../complaints/services/warning_service.dart';

class DepartmentWarningsScreen extends ConsumerStatefulWidget {
  const DepartmentWarningsScreen({super.key});

  @override
  ConsumerState<DepartmentWarningsScreen> createState() => _DepartmentWarningsScreenState();
}

class _DepartmentWarningsScreenState extends ConsumerState<DepartmentWarningsScreen> {
  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final warningsStream = currentUser == null
        ? Stream<List<Map<String, dynamic>>>.empty()
        : ref.watch(warningProvider).getDepartmentWarnings(currentUser.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Department Warnings'),
        backgroundColor: Colors.red.shade700,
        leading: const BackButton(color: Colors.white),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: warningsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final warnings = snapshot.data!;

          if (warnings.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.check_circle, size: 64, color: Colors.green),
                   SizedBox(height: 16),
                   Text('No Warnings! Keep up the good work.'),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: warnings.length,
            itemBuilder: (context, index) {
              final w = warnings[index];
              final isRead = w['is_read'] as bool? ?? false;
              final date = DateTime.parse(w['created_at']);
              
              return Card(
                color: isRead ? Colors.white : Colors.red.shade50,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.warning, color: Colors.red),
                  title: Text(w['message'] ?? 'Warning Issued'),
                  subtitle: Text('Date: ${date.day}/${date.month}/${date.year} • Status: ${isRead ? "Read" : "Unread"}'),
                  trailing: isRead 
                     ? const Icon(Icons.check, color: Colors.green)
                     : ElevatedButton(
                         onPressed: () {
                           ref.read(warningProvider).markAsRead(w['id']);
                         },
                         style: ElevatedButton.styleFrom(
                           backgroundColor: Colors.white,
                           foregroundColor: Colors.red,
                           side: const BorderSide(color: Colors.red),
                         ),
                         child: const Text('Mark Read'),
                       ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
