import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../complaints/services/complaint_service.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/language_switcher.dart';
import '../../../core/localization/app_localizations.dart';
import '../widgets/dashboard_stats.dart';

class AdminHomeScreen extends ConsumerStatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  ConsumerState<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends ConsumerState<AdminHomeScreen> {
  String? _statusFilter;
  bool _hasSelectedStats = false; // New state to track if a stat has been clicked

  @override
  Widget build(BuildContext context) {
    // Stream of all complaints
    final complaintsStream = ref.watch(complaintProvider).getAllComplaints();

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.translate('admin_dashboard')),
        actions: const [LanguageSwitcher()],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: complaintsStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
            final allComplaints = snapshot.data!;
            
            // Filter Logic
            List<Map<String, dynamic>> filteredComplaints = [];
            if (_hasSelectedStats) {
               filteredComplaints = _statusFilter == null
                  ? allComplaints
                  : allComplaints.where((c) => (c['status']?.toString().toLowerCase() ?? '') == _statusFilter?.toLowerCase()).toList();
            }
  
            // Calculate Overdue
            final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
            final overdueComplaints = allComplaints.where((c) {
              final dynamic createdRaw = c['created_at'];
              DateTime? createdAt;
              if (createdRaw is DateTime) {
                createdAt = createdRaw;
              } else if (createdRaw is String) {
                createdAt = DateTime.tryParse(createdRaw);
              } else if (createdRaw != null && createdRaw.runtimeType.toString().contains('Timestamp')) {
                 // Handle Firestore Timestamp if needed, though service usually converts
                 createdAt = (createdRaw as dynamic).toDate();
              }

              if (createdAt == null) return false;

              final status = c['status']?.toString().toLowerCase() ?? 'pending';
              return status != 'resolved' && status != 'rejected' && createdAt.isBefore(sevenDaysAgo);
            }).toList();

            final deptCount = 2; // Mock department count

            return Column(
                  children: [
                    DashboardStats(
                      complaints: allComplaints, 
                      currentFilter: _statusFilter,
                      isSelectionActive: _hasSelectedStats,
                      overdueCount: overdueComplaints.length,
                      onOverdueSelected: () {
                         showDialog(
                           context: context,
                           builder: (ctx) => AlertDialog(
                             title: const Text('Overdue Complaints (>7 Days)'),
                             content: overdueComplaints.isEmpty
                              ? const Text('No complaints are overdue.')
                              : SizedBox(
                                  width: double.maxFinite,
                                  height: 300,
                                  child: ListView.builder(
                                    itemCount: overdueComplaints.length,
                                    itemBuilder: (ctx, i) {
                                      final c = overdueComplaints[i];
                                      return ListTile(
                                        leading: const Icon(Icons.warning, color: Colors.red),
                                        title: Text(c['title'] ?? 'No Title'),
                                        subtitle: Text(c['complaint_id'] ?? ''),
                                        onTap: () => context.push('/complaint-detail', extra: c),
                                      );
                                    },
                                  ),
                                ),
                             actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
                           ),
                         );
                      },
                      onFilterSelected: (filter) => setState(() {
                        _statusFilter = filter;
                        _hasSelectedStats = true; // Activate selection
                      }),
                      departmentCount: deptCount,
                      onDepartmentTap: () => context.push('/departments-list'),
                    ),
                    const Divider(),
                    Expanded(
                      child: !_hasSelectedStats
                          ? const Center(
                              child: Text(
                                'Select a status above to view complaints.',
                                style: TextStyle(fontSize: 16, color: Colors.grey),
                              ),
                            )
                          : filteredComplaints.isEmpty
                              ? const Center(child: Text('No complaints match filter.'))
                              : ListView.builder(
                                  itemCount: filteredComplaints.length,
                                  padding: const EdgeInsets.only(bottom: 20),
                                  itemBuilder: (context, index) {
                                    final c = filteredComplaints[index];
                                    final status = c['status']?.toString() ?? 'pending';
                                    return TweenAnimationBuilder<double>(
                                        tween: Tween(begin: 0.0, end: 1.0),
                                        duration: Duration(milliseconds: 400 + (index * 50)), // Staggered
                                        curve: Curves.easeOutQuad,
                                        builder: (context, value, child) {
                                          return Transform.translate(
                                            offset: Offset(0, 30 * (1 - value)),
                                            child: Opacity(opacity: value, child: child),
                                          );
                                        },
                                        child: Card(
                                          elevation: 2,
                                          shadowColor: Colors.black12,
                                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          child: ListTile(
                                            leading: CircleAvatar(
                                              backgroundColor: _getStatusColor(status).withOpacity(0.1),
                                              child: Icon(_getStatusIcon(status), color: _getStatusColor(status)),
                                            ),
                                            title: Text(c['title'] ?? 'No Title', style: const TextStyle(fontWeight: FontWeight.bold)),
                                            subtitle: Text(
                                              'ID: ${c['complaint_id'] ?? ''} • ${status.toUpperCase()}',
                                              style: TextStyle(color: Colors.grey.shade600),
                                            ),
                                            trailing: Container(
                                               decoration: BoxDecoration(
                                                  color: Colors.grey.shade100,
                                                  borderRadius: BorderRadius.circular(8)
                                               ),
                                               padding: const EdgeInsets.all(8),
                                               child: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                                            ),
                                            onTap: () => context.push('/complaint-detail', extra: c),
                                          ),
                                        ));
                                  },
                                ),
                    ),
                  ],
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
