import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/firebase_auth_provider.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../complaints/services/complaint_service.dart';
import '../../complaints/services/warning_service.dart';
import '../widgets/dashboard_stats.dart';

class DepartmentHomeScreen extends ConsumerStatefulWidget {
  const DepartmentHomeScreen({super.key});

  @override
  ConsumerState<DepartmentHomeScreen> createState() => _DepartmentHomeScreenState();
}

class _DepartmentHomeScreenState extends ConsumerState<DepartmentHomeScreen> {
  String _statusFilter = 'All';
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchUnreadWarnings();
  }

  Future<void> _fetchUnreadWarnings() async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) return;

    final warnings = await ref.read(warningProvider).getDepartmentWarnings(currentUser.id).first;
    final unread = warnings.where((w) => !(w['is_read'] as bool? ?? false)).length;

    if (mounted) {
      setState(() {
        _unreadCount = unread;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final departmentId = currentUser?.id ?? '';
    final stream = ref.watch(complaintProvider).getDepartmentComplaints(departmentId: departmentId);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Department Portal'),
        actions: [
          Stack(children: [
            IconButton(
              onPressed: () {
                if (currentUser != null) {
                  context.push('/department-warnings');
                  setState(() => _unreadCount = 0);
                }
              },
              icon: const Icon(Icons.notifications),
            ),
            if (_unreadCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)),
                  constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                  child: Text('$_unreadCount', style: const TextStyle(color: Colors.white, fontSize: 10), textAlign: TextAlign.center),
                ),
              ),
          ]),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(children: [
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: stream,
          builder: (context, snapshot) {
            if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

            final allComplaints = snapshot.data!;
            final filteredComplaints = _statusFilter == 'All'
                ? allComplaints
                : allComplaints.where((c) => (c['status']?.toString().toLowerCase() ?? '') == _statusFilter.toLowerCase()).toList();

            return Expanded(
              child: Column(children: [
                DashboardStats(
                  complaints: allComplaints,
                  onFilterSelected: (filter) => setState(() => _statusFilter = filter ?? 'All'),
                  currentFilter: _statusFilter,
                  isSelectionActive: true,
                  overdueCount: allComplaints.where((c) {
                    final dynamic createdRaw = c['created_at'];
                    DateTime? created;
                    if (createdRaw is DateTime) {
                      created = createdRaw;
                    } else if (createdRaw is String) {
                      created = DateTime.tryParse(createdRaw);
                    } else if (createdRaw != null && createdRaw.runtimeType.toString().contains('Timestamp')) {
                       created = (createdRaw as dynamic).toDate();
                    }
                    if (created == null) return false;
                    final status = c['status']?.toString().toLowerCase() ?? '';
                    return DateTime.now().difference(created).inDays >= 7 && status != 'resolved' && status != 'rejected';
                  }).length,
                  categoryCount: allComplaints.map((e) => e['category_id']).toSet().length,
                  onCategoryTap: () => context.push('/manage-categories'),
                  departmentCount: 1,
                  onDepartmentTap: null,
                ),
                const Divider(height: 1),
                if (filteredComplaints.isEmpty)
                  const Expanded(child: Center(child: Text('No complaints match filter.')))
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredComplaints.length,
                      itemBuilder: (context, index) {
                        final c = filteredComplaints[index];
                        final status = c['status']?.toString() ?? 'pending';
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ExpansionTile(
                            leading: CircleAvatar(backgroundColor: _getStatusColor(status).withOpacity(0.1), child: Icon(_getStatusIcon(status), color: _getStatusColor(status))),
                            title: Text(c['title'] ?? 'No Title', style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${c['complaint_id'] ?? ''}  ${status.toUpperCase()}'),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text('Description: ${c['description'] ?? 'N/A'}'),
                                  const SizedBox(height: 8),
                                  Text('Address: ${c['address'] ?? 'N/A'}'),
                                  const SizedBox(height: 16),
                                  const Text('Update Status:', style: TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  Wrap(spacing: 8, runSpacing: 8, children: [
                                    _statusButton(c['id'], 'in_progress', Colors.blue, 'In Progress'),
                                    _statusButton(c['id'], 'resolved', Colors.green, 'Resolved'),
                                    _statusButton(c['id'], 'rejected', Colors.red, 'Rejected'),
                                  ]),
                                ]),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ]),
            );
          },
        ),
      ]),
    );
  }

  Widget _statusButton(String complaintId, String status, Color color, String label) {
    return ElevatedButton(
      onPressed: () async {
        await ref.read(complaintProvider).updateStatus(complaintId, status);
        if (mounted) setState(() {});
      },
      style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white),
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
