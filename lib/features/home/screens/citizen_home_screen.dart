import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../complaints/services/complaint_service.dart';
import '../../../core/providers/firebase_auth_provider.dart';
import '../../../core/widgets/app_drawer.dart';
import '../widgets/dashboard_stats.dart';
import '../../chatbot/widgets/chatbot_fab.dart';

class CitizenHomeScreen extends ConsumerStatefulWidget {
  final String? initialFilter;
  const CitizenHomeScreen({super.key, this.initialFilter});

  @override
  ConsumerState<CitizenHomeScreen> createState() => _CitizenHomeScreenState();
}

class _CitizenHomeScreenState extends ConsumerState<CitizenHomeScreen> {
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    _statusFilter = widget.initialFilter;
  }


  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final stream = ref.watch(complaintProvider).getMyComplaints(citizenId: currentUser?.id ?? 'citizen1');

    final isMyComplaintsMode = widget.initialFilter != null;

    return Scaffold(
      drawer: isMyComplaintsMode ? null : const AppDrawer(),
      appBar: AppBar(
        title: Text(isMyComplaintsMode ? 'My Complaints' : 'Citizen Dashboard'),
      ),
      floatingActionButtonLocation: isMyComplaintsMode ? null : FloatingActionButtonLocation.centerFloat,
      floatingActionButton: isMyComplaintsMode 
          ? null 
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const ChatbotFAB(heroTag: 'chatbot_fab'),
                  FloatingActionButton.extended(
                    heroTag: 'new_complaint_fab',
                    onPressed: () => context.push('/new-complaint'),
                    label: const Text('New Complaint'),
                    icon: const Icon(Icons.add),
                    backgroundColor: Theme.of(context).primaryColor,
                  ),
                ],
              ),
            ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final List<Map<String, dynamic>> allComplaints = snapshot.data!;
          
          if (allComplaints.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.assignment_turned_in_outlined, size: 64, color: Colors.green),
                  SizedBox(height: 16),
                  Text('No complaints yet.', style: TextStyle(fontSize: 18)),
                  Text('Tap + to file a new complaint.'),
                ],
              ),
            );
          }

          // Filter Logic
          List<Map<String, dynamic>> filteredComplaints = [];
          if (_statusFilter != null && _statusFilter != 'All') {
              filteredComplaints = allComplaints.where((c) => 
                (c['status']?.toString().toLowerCase() ?? '') == _statusFilter?.toLowerCase()).toList();
          } else {
              filteredComplaints = allComplaints;
          }

          return Column(
            children: [
              if (widget.initialFilter == null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: DashboardStats(
                    complaints: allComplaints,
                    currentFilter: _statusFilter == 'All' ? null : _statusFilter,
                    
                    onFilterSelected: (filter) {
                      setState(() => _statusFilter = filter ?? 'All');
                    },
                    showOverdue: false, 
                    isSelectionActive: _statusFilter != null,
                  ),
                ),
                
              if (widget.initialFilter == null) const Divider(),
              
              Expanded(
                child: _statusFilter == null
                    ? const Center(
                        child: Text(
                          'Select a status above to view specific complaints.',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : filteredComplaints.isEmpty
                        ? const Center(child: Text('No complaints match filter.'))
                          : ListView.builder(
                              itemCount: filteredComplaints.length,
                              padding: const EdgeInsets.only(bottom: 80),
                              itemBuilder: (context, index) {
                                final c = filteredComplaints[index];
                                final status = c['status']?.toString() ?? 'pending';
                                
                                return TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0.0, end: 1.0),
                                  duration: Duration(milliseconds: 400 + (index * 100)),
                                  curve: Curves.easeOutQuad,
                                  builder: (context, value, child) {
                                    return Transform.translate(
                                      offset: Offset(0, 50 * (1 - value)),
                                      child: Opacity(opacity: value, child: child),
                                    );
                                  },
                                  child: Card(
                                    elevation: 3,
                                    shadowColor: Colors.black26,
                                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.all(12),
                                      leading: CircleAvatar(
                                        radius: 25,
                                        backgroundColor: _getStatusColor(status).withOpacity(0.1),
                                        child: Icon(
                                          _getStatusIcon(status), 
                                          color: _getStatusColor(status)
                                        ),
                                      ),
                                      title: Text(
                                        c['title'] ?? 'No Title', 
                                        style: const TextStyle(fontWeight: FontWeight.bold)
                                      ),
                                      subtitle: Padding(
                                        padding: const EdgeInsets.only(top: 6.0),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                             Row(
                                               children: [
                                                 Container(
                                                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                   decoration: BoxDecoration(
                                                     color: _getStatusColor(status).withOpacity(0.1),
                                                     borderRadius: BorderRadius.circular(8)
                                                   ),
                                                   child: Text(
                                                     status.toUpperCase(),
                                                     style: TextStyle(
                                                       fontSize: 10, 
                                                       color: _getStatusColor(status), 
                                                       fontWeight: FontWeight.w600
                                                     )
                                                   ),
                                                 ),
                                                 const SizedBox(width: 8),
                                                 Text(c['complaint_id'] ?? '', style: TextStyle(fontSize: 12, color: Colors.grey.shade600))
                                               ],
                                             ),
                                             const SizedBox(height: 4),
                                             Text(
                                               c['description'] ?? '', 
                                               maxLines: 2, 
                                               overflow: TextOverflow.ellipsis,
                                               style: TextStyle(fontSize: 13, color: Colors.grey.shade700)
                                             ),
                                          ],
                                        ),
                                      ),
                                      isThreeLine: true,
                                      onTap: () => context.push('/complaint-detail', extra: c),
                                      trailing: Container(
                                        decoration: BoxDecoration(
                                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                                          shape: BoxShape.circle,
                                        ),
                                        child: IconButton(
                                          icon: const Icon(Icons.arrow_forward_ios, size: 16),
                                          color: Theme.of(context).primaryColor,
                                          onPressed: () => context.push('/complaint-detail', extra: c),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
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
