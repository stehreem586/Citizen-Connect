import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/providers/mock_data.dart';
import '../../../core/providers/firebase_auth_provider.dart';
import '../../complaints/services/warning_service.dart';

class ComplaintDetailScreen extends ConsumerWidget {
  final Map<String, dynamic> complaint;

  const ComplaintDetailScreen({super.key, required this.complaint});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lat = complaint['latitude'] as double?;
    final lng = complaint['longitude'] as double?;
    final hasLocation = lat != null && lng != null;
    final status = complaint['status']?.toString() ?? 'pending';
    final isResolved = status.toLowerCase() == 'resolved';

    final reporter = (complaint['citizen_id'] != null)
        ? MockDataRepository.getUser(complaint['citizen_id'] as String)
        : null;
    final reporterName = reporter?.name;

    final feedbackList = MockDataRepository.getFeedbackForComplaint(complaint['id']);
    final existingFeedback = feedbackList.isEmpty ? null : feedbackList.first;

    final currentUser = ref.watch(currentUserProvider);
    final isOwner = currentUser != null && currentUser.id == complaint['citizen_id'];

    final userRole = ref.watch(userRoleProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(complaint['complaint_id'] ?? 'Complaint Details'),
        backgroundColor: const Color(0xFF1B5E20),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _buildStatusChip(status),
            if (reporterName != null)
              Chip(
                avatar: const Icon(Icons.person, size: 16),
                label: Text('By: $reporterName'),
                backgroundColor: Colors.grey.shade200,
              ),
          ]),
          const SizedBox(height: 16),
          Text(complaint['title'] ?? 'No Title', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text('Submitted on: ${_formatDate(complaint['created_at'])}', style: const TextStyle(color: Colors.grey)),
          if (isResolved) ...[
            const Divider(height: 32),
            const Text('Feedback', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            if (existingFeedback != null)
              Card(
                color: Colors.amber.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: List.generate(5, (i) => Icon(i < (existingFeedback['rating'] as int) ? Icons.star : Icons.star_border, color: Colors.amber, size: 20))),
                    if ((existingFeedback['comment'] as String?)?.isNotEmpty ?? false)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(existingFeedback['comment'] ?? ''),
                      ),
                  ]),
                ),
              )
            else if (isOwner)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showRatingDialog(context, complaint['id']),
                  icon: const Icon(Icons.star),
                  label: const Text('Rate Service'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                ),
              )
            else
              const Text('No feedback yet.', style: TextStyle(color: Colors.grey)),
          ],
          const Divider(height: 32),
          const Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 8),
          Text(complaint['description'] ?? 'No Description provided.'),
          const SizedBox(height: 24),
          const Text('Location', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 8),
          Text(complaint['address'] ?? 'No Address provided.'),
          const SizedBox(height: 16),
          if (hasLocation)
            SizedBox(
              height: 200,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: FlutterMap(
                  options: MapOptions(initialCenter: LatLng(lat!, lng!), initialZoom: 15, interactionOptions: const InteractionOptions(flags: InteractiveFlag.none)),
                  children: [
                    TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.app'),
                    MarkerLayer(markers: [
                      Marker(point: LatLng(lat, lng), width: 80, height: 80, child: const Icon(Icons.location_on, color: Colors.red, size: 40)),
                    ]),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 32),
          _buildWarningSection(context, ref, userRole, complaint),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    final statusColor = _getStatusColor(status);

    return Chip(
      label: Text(status.toUpperCase()),
      backgroundColor: statusColor.withOpacity(0.2),
      avatar: Icon(_getStatusIcon(status), color: statusColor),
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

  String _formatDate(dynamic dateValue) {
    if (dateValue == null) return 'N/A';
    try {
      final date = dateValue is DateTime ? dateValue : DateTime.parse(dateValue.toString());
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return dateValue.toString();
    }
  }

  Widget _buildWarningSection(BuildContext context, WidgetRef ref, String? role, Map<String, dynamic> complaint) {
    if (role != 'admin') {
      return const SizedBox.shrink();
    }

    final createdAtStr = complaint['created_at'];
    if (createdAtStr == null) return const SizedBox.shrink();

    final created = DateTime.tryParse(createdAtStr.toString());
    if (created == null) return const SizedBox.shrink();

    final now = DateTime.now();
    final diff = now.difference(created).inDays;
    final status = complaint['status']?.toString().toLowerCase() ?? '';

    if (status == 'resolved' || status == 'rejected') return const SizedBox.shrink();

    final isOverdue = diff >= 7;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.red.shade200)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Admin Actions', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
        const SizedBox(height: 8),
        Text('Complaint is $diff days old.'),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: isOverdue ? () => _sendWarning(context, ref, complaint) : null,
          icon: const Icon(Icons.warning),
          label: const Text('Send Warning to Department'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, disabledBackgroundColor: Colors.grey.shade300),
        ),
        if (!isOverdue)
          const Padding(padding: EdgeInsets.only(top: 4.0), child: Text('Warning available after 7 days.', style: TextStyle(fontSize: 12, color: Colors.grey))),
      ]),
    );
  }

  Future<void> _sendWarning(BuildContext context, WidgetRef ref, Map<String, dynamic> complaint) async {
    final messageController = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Send Warning'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('This will send a formal warning to the assigned department.'),
          const SizedBox(height: 16),
          TextField(controller: messageController, decoration: const InputDecoration(labelText: 'Warning Message', border: OutlineInputBorder(), hintText: 'e.g. Complaint unresolved for > 7 days.'), maxLines: 2),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final deptId = complaint['department_id'];
              if (deptId == null) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: No Department Assigned')));
                return;
              }

              try {
                await ref.read(warningProvider).sendWarning(
                  departmentId: deptId.toString(),
                  complaintId: complaint['id']?.toString(),
                  message: messageController.text.isEmpty
                      ? 'Complaint #${complaint['complaint_id']} is overdue (>7 days).'
                      : messageController.text,
                );

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Warning Sent!')));
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error sending warning: $e')));
                }
              }
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _showRatingDialog(BuildContext context, String complaintId) {
    int rating = 5;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setDialogState) => AlertDialog(
        title: const Text('Rate Service'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('How satisfied are you with the resolution?'),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (index) {
            return IconButton(
              icon: Icon(index < rating ? Icons.star : Icons.star_border, color: Colors.amber, size: 32),
              onPressed: () => setDialogState(() => rating = index + 1),
            );
          })),
          const SizedBox(height: 16),
          TextField(controller: commentController, decoration: const InputDecoration(labelText: 'Comment (Optional)', border: OutlineInputBorder()), maxLines: 2),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: () {
            MockDataRepository.addFeedback({'complaint_uid': complaintId, 'rating': rating, 'comment': commentController.text.trim()});
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feedback submitted!')));
          }, child: const Text('Submit')),
        ],
      )),
    );
  }
}
