import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../complaints/services/complaint_service.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/providers/firebase_auth_provider.dart';

class DepartmentComplaintsScreen extends ConsumerStatefulWidget {
  const DepartmentComplaintsScreen({super.key});

  @override
  ConsumerState<DepartmentComplaintsScreen> createState() => _DepartmentComplaintsScreenState();
}

class _DepartmentComplaintsScreenState extends ConsumerState<DepartmentComplaintsScreen> {
  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final departmentId = currentUser?.id ?? '';
    final stream = ref.watch(complaintProvider).getDepartmentComplaints(departmentId: departmentId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Complaints'),
      ),
      drawer: const AppDrawer(),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final complaints = snapshot.data!;
          if (complaints.isEmpty) return const Center(child: Text('No complaints assigned.'));

          return ListView.builder(
            itemCount: complaints.length,
            itemBuilder: (context, index) {
              final c = complaints[index];
              final status = c['status']?.toString() ?? 'pending';
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(status).withOpacity(0.1),
                    child: Icon(_getStatusIcon(status), color: _getStatusColor(status)),
                  ),
                  title: Text(c['title'] ?? 'No Title'),
                  subtitle: Text('${c['complaint_id'] ?? ''} • ${status.toUpperCase()}'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Description: ${c['description'] ?? 'N/A'}'),
                          const SizedBox(height: 8),
                          Text('Address: ${c['address'] ?? 'N/A'}'),
                          const SizedBox(height: 16),
                          const Text('Update Status:', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _statusButton(c['id'], 'in_progress', Colors.blue, 'In Progress'),
                              _statusButton(c['id'], 'resolved', Colors.green, 'Resolved'),
                              _statusButton(c['id'], 'rejected', Colors.red, 'Rejected'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _statusButton(String id, String status, Color color, String label) {
    return ElevatedButton(
      onPressed: () async {
        try {
          await ref.read(complaintProvider).updateStatus(id, status);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Status updated to: $label'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error updating status: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Text(label),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending': return Colors.orange;
      case 'in progress':
      case 'in_progress': return Colors.blue;
      case 'resolved': return Colors.green;
      case 'rejected': return Colors.red;
      default: return Colors.grey;
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending': return Icons.hourglass_top;
      case 'in progress':
      case 'in_progress': return Icons.autorenew;
      case 'resolved': return Icons.check_circle;
      case 'rejected': return Icons.cancel;
      default: return Icons.help_outline;
    }
  }
}
