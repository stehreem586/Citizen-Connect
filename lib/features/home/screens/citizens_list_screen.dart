import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_state.dart';

class CitizensListScreen extends ConsumerWidget {
  const CitizensListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Mock citizens data
    final mockCitizens = [
      {'id': 'citizen1', 'full_name': 'John Citizen', 'email': 'john@example.com', 'phone': '03001234567', 'role': 'citizen'},
    ];
    final stream = Stream.value(mockCitizens);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Citizens'),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final citizens = snapshot.data!;
          if (citizens.isEmpty) return const Center(child: Text('No registered citizens found.'));

          return ListView.builder(
            itemCount: citizens.length,
            itemBuilder: (context, index) {
              final citizen = citizens[index];
              final isBanned = citizen['is_banned'] ?? false;
              
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isBanned ? Colors.grey : Theme.of(context).primaryColor,
                    child: Icon(
                      isBanned ? Icons.block : Icons.person,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    citizen['full_name'] ?? 'No Name',
                    overflow: TextOverflow.ellipsis, // Handle long names
                  ),
                  subtitle: Text(
                    'CNIC: ${citizen['cnic'] ?? 'N/A'}\nPhone: ${citizen['phone'] ?? 'N/A'}',
                    overflow: TextOverflow.ellipsis, // Handle long text
                    maxLines: 2,
                  ),
                  isThreeLine: true,
                  trailing: SizedBox(
                    width: 100, // Constrain trailing button width
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isBanned ? Colors.green : Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), // Smaller padding
                      ),
                      icon: Icon(
                        isBanned ? Icons.check_circle : Icons.block,
                        size: 16, // Smaller icon
                      ),
                      label: Text(
                        isBanned ? 'Unban' : 'Ban',
                        style: const TextStyle(fontSize: 12), // Smaller text
                      ),
                      onPressed: () => _toggleBan(context, ref, citizen['id'], !isBanned),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _toggleBan(BuildContext context, WidgetRef ref, String userId, bool banStatus) async {
    try {
      await ref.read(authServiceProvider).toggleBan(userId);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ban status updated successfully')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating ban status: $e')),
        );
      }
    }
  }
}
