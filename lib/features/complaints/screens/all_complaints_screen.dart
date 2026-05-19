import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../complaints/services/complaint_service.dart';

class AllComplaintsScreen extends ConsumerStatefulWidget {
  const AllComplaintsScreen({super.key});

  @override
  ConsumerState<AllComplaintsScreen> createState() => _AllComplaintsScreenState();
}

class _AllComplaintsScreenState extends ConsumerState<AllComplaintsScreen> {
  @override
  Widget build(BuildContext context) {
    final complaintsStream = ref.watch(complaintProvider).getAllComplaints();

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Complaints'),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: complaintsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final complaints = snapshot.data!;

          if (complaints.isEmpty) {
            return const Center(child: Text('No complaints found.'));
          }

          return ListView.builder(
            itemCount: complaints.length,
            itemBuilder: (context, index) {
              final c = complaints[index];
              final status = c['status']?.toString() ?? 'pending';
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(status).withOpacity(0.1),
                    child: Icon(_getStatusIcon(status), color: _getStatusColor(status)),
                  ),
                  title: Text(c['title'] ?? 'No Title'),
                  subtitle: Text('${c['complaint_id'] ?? ''} • ${status.toUpperCase()}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/complaint-detail', extra: c),
                ),
              );
            },
          );
        },
      ),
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
      case 'pending': return Icons.hourglass_empty;
      case 'in progress':
      case 'in_progress': return Icons.engineering;
      case 'resolved': return Icons.check_circle;
      case 'rejected': return Icons.cancel;
      default: return Icons.help_outline;
    }
  }
}
