import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/providers/mock_data.dart';
import '../../../core/providers/firebase_auth_provider.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  DateTimeRange? _dateRange;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complaint Reports')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(children: [
                const Text('Select Date Range', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Flexible(child: Text(_dateRange == null ? 'No Date Selected' : '${_formatDate(_dateRange!.start)} - ${_formatDate(_dateRange!.end)}', overflow: TextOverflow.ellipsis, textAlign: TextAlign.center)),
                  const SizedBox(width: 16),
                  ElevatedButton(onPressed: _pickDateRange, child: const Text('Pick Dates')),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _isLoading || _dateRange == null ? null : _generatePdf,
              icon: _isLoading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.picture_as_pdf),
              label: const Text('Generate PDF Report'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
            ),
          ),
          if (_dateRange == null)
            const Padding(padding: EdgeInsets.only(top: 16.0), child: Text('Please select a date range to generate report.', style: TextStyle(color: Colors.grey))),
        ]),
      ),
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime.now(), initialDateRange: _dateRange);
    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  Future<void> _generatePdf() async {
    setState(() => _isLoading = true);

    try {
      final startDate = _dateRange!.start;
      final endDate = _dateRange!.end.add(const Duration(days: 1));
      final role = ref.watch(userRoleProvider);
      final user = ref.watch(currentUserProvider);

      final complaints = MockDataRepository.getComplaints().where((c) {
        final cDate = c.createdAt;
        final withinRange = cDate.isAfter(startDate.subtract(const Duration(seconds: 1))) && cDate.isBefore(endDate);
        if (!withinRange) return false;
        if (role == 'department' && user != null) {
          return c.departmentId == user.id;
        }
        return true;
      }).toList();

      if (complaints.isEmpty) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No complaints found in this range.')));
        return;
      }

      final pdf = pw.Document();
      pdf.addPage(pw.MultiPage(pageFormat: PdfPageFormat.a4, build: (context) => [
            pw.Header(level: 0, child: pw.Text('Citizen Connect - Complaint Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold))),
            pw.Text('Period: ${_formatDate(_dateRange!.start)} to ${_formatDate(_dateRange!.end)}'),
            pw.Text('Total Complaints: ${complaints.length}'),
            pw.SizedBox(height: 20),
            pw.Table.fromTextArray(headers: ['ID', 'Title', 'Citizen', 'Status', 'Date'], data: complaints.map((c) {
              final citizen = MockDataRepository.getUser(c.citizenId);
              return [
                c.id,
                c.title,
                citizen?.name ?? 'Unknown',
                c.status,
                _formatDate(c.createdAt),
              ];
            }).toList(), border: pw.TableBorder.all(), headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold), headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300)),
          ]));

      await Printing.sharePdf(bytes: await pdf.save(), filename: 'report.pdf');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error generating PDF: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
