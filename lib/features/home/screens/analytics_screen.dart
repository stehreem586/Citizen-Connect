import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../core/providers/mock_data.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  List<Map<String, dynamic>> _complaints = [];
  Map<String, int> _statusCounts = {};
  Map<String, int> _categoryCounts = {};
  Map<String, int> _departmentCounts = {};
  List<Map<String, dynamic>> _weeklyTrends = [];
  double _avgResolutionTimeHours = 0;
  double _avgRating = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchAnalyticsData();
  }

  Future<void> _fetchAnalyticsData() async {
    setState(() => _isLoading = true);

    try {
      final complaints = MockDataRepository.getComplaints();

      _complaints = complaints.map((c) => {
        'id': c.id,
        'title': c.title,
        'description': c.description,
        'status': c.status,
        'created_at': c.createdAt.toIso8601String(),
        'resolved_at': c.status == 'Resolved' ? c.createdAt.add(const Duration(days: 3)).toIso8601String() : null,
        'category_id': c.categoryId,
        'category_name': c.categoryName,
        'department_id': c.departmentId,
        'department_name': c.departmentName,
      }).toList();

      _avgRating = 4.0; // static value for mock

      _processStatusCounts(_complaints);
      _processCategoryCounts(_complaints);
      _processDepartmentCounts(_complaints);
      _processResolutionTime(_complaints);
      _processTrends(_complaints);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _processStatusCounts(List<Map<String, dynamic>> data) {
    _statusCounts = {
      'Pending': 0,
      'In Progress': 0,
      'Resolved': 0,
      'Rejected': 0,
    };
    for (var c in data) {
      final status = c['status'] as String? ?? 'Pending';
      _statusCounts[status] = (_statusCounts[status] ?? 0) + 1;
    }
  }

  void _processCategoryCounts(List<Map<String, dynamic>> data) {
    _categoryCounts = {};
    for (var c in data) {
      final catName = c['category_name'] as String? ?? 'Uncategorized';
      _categoryCounts[catName] = (_categoryCounts[catName] ?? 0) + 1;
    }
  }

  void _processDepartmentCounts(List<Map<String, dynamic>> data) {
    _departmentCounts = {};
    for (var c in data) {
      final deptName = c['department_name'] as String? ?? 'Unknown';
      _departmentCounts[deptName] = (_departmentCounts[deptName] ?? 0) + 1;
    }
  }

  void _processResolutionTime(List<Map<String, dynamic>> data) {
    int totalResolved = 0;
    int totalHours = 0;

    for (var c in data) {
      if (c['status'] == 'Resolved' && c['resolved_at'] != null) {
        final start = _parseDate(c['created_at']);
        final end = _parseDate(c['resolved_at']);
        if (start == null || end == null) continue;
        totalHours += end.difference(start).inHours;
        totalResolved++;
      }
    }

    _avgResolutionTimeHours = totalResolved > 0 ? totalHours / totalResolved : 0;
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  void _processTrends(List<Map<String, dynamic>> data) {
    _weeklyTrends = [];
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final count = data.where((c) {
        final cDate = _parseDate(c['created_at']);
        if (cDate == null) return false;
        return DateFormat('yyyy-MM-dd').format(cDate) == dateStr;
      }).length;
      _weeklyTrends.add({'date': DateFormat('MM/dd').format(date), 'count': count});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        bottom: TabBar(controller: _tabController, tabs: const [Tab(text: 'Overview'), Tab(text: 'Categories'), Tab(text: 'Departments')], labelColor: Colors.white, unselectedLabelColor: Colors.white70, indicatorColor: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(controller: _tabController, children: [_buildOverviewTab(), _buildCategoriesTab(), _buildDepartmentsTab()]),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _buildSummaryCards(),
        const SizedBox(height: 24),
        const Text('Complaints per Day (Last 7 Days)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 16),
        SizedBox(height: 200, child: _buildTrendLineChart()),
        const SizedBox(height: 24),
        const Text('Status Distribution', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 16),
        SizedBox(height: 250, child: _buildStatusPieChart()),
      ]),
    );
  }

  Widget _buildCategoriesTab() {
    return Center(child: _categoryCounts.isEmpty ? const Text('No category data available') : Padding(padding: const EdgeInsets.all(16), child: _buildCategoryPieChart()));
  }

  Widget _buildDepartmentsTab() {
    return Center(child: _departmentCounts.isEmpty ? const Text('No department data available') : Padding(padding: const EdgeInsets.all(16), child: _buildDepartmentBarChart()));
  }

  Widget _buildSummaryCards() {
    return GridView.count(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.5, children: [
      _MetricCard(label: 'Total Complaints', value: _complaints.length.toString(), color: Colors.blue),
      _MetricCard(label: 'Avg Resolution', value: '${_avgResolutionTimeHours.toStringAsFixed(1)} hrs', color: Colors.purple),
      _MetricCard(label: 'Pending', value: _statusCounts['Pending'].toString(), color: Colors.orange),
      _MetricCard(label: 'Resolved', value: _statusCounts['Resolved'].toString(), color: Colors.green),
    ]);
  }

  Widget _buildTrendLineChart() {
    return LineChart(LineChartData(gridData: const FlGridData(show: true), titlesData: FlTitlesData(bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) {
      if (value.toInt() >= 0 && value.toInt() < _weeklyTrends.length) {
        return Padding(padding: const EdgeInsets.only(top: 8.0), child: Text(_weeklyTrends[value.toInt()]['date'], style: const TextStyle(fontSize: 10)));
      }
      return const Text('');
    })), leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, interval: 1, reservedSize: 30)), topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false))), borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey.withOpacity(0.3))), lineBarsData: [LineChartBarData(spots: _weeklyTrends.asMap().entries.map((e) => FlSpot(e.key.toDouble(), (e.value['count'] as int).toDouble())).toList(), isCurved: true, color: Colors.teal, barWidth: 3, dotData: const FlDotData(show: true), belowBarData: BarAreaData(show: true, color: Colors.teal.withOpacity(0.1)))],));
  }

  Widget _buildStatusPieChart() {
    return PieChart(PieChartData(sections: _statusCounts.entries.map((e) {
      final color = _getStatusColor(e.key);
      return PieChartSectionData(value: e.value.toDouble(), title: '${e.value}', color: color, radius: 50, titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white));
    }).toList(), sectionsSpace: 2, centerSpaceRadius: 40));
  }

  Widget _buildCategoryPieChart() {
    return PieChart(PieChartData(sections: _categoryCounts.entries.map((e) {
      return PieChartSectionData(value: e.value.toDouble(), title: '${e.key}\n${e.value}', color: Colors.primaries[_categoryCounts.keys.toList().indexOf(e.key) % Colors.primaries.length], radius: 80, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white));
    }).toList(), sectionsSpace: 2, centerSpaceRadius: 30));
  }

  Widget _buildDepartmentBarChart() {
    final keys = _departmentCounts.keys.toList();
    return BarChart(BarChartData(alignment: BarChartAlignment.spaceAround, maxY: _departmentCounts.values.isEmpty ? 10 : (_departmentCounts.values.reduce((a, b) => a > b ? a : b) + 2).toDouble(), barTouchData: BarTouchData(enabled: true), titlesData: FlTitlesData(show: true, bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) {
      if (value.toInt() >= 0 && value.toInt() < keys.length) {
        return Padding(padding: const EdgeInsets.only(top: 8.0), child: Text(keys[value.toInt()].split(' ').first, style: const TextStyle(fontSize: 10)));
      }
      return const Text('');
    })), leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, interval: 1, reservedSize: 30)), topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)), rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false))), gridData: const FlGridData(show: true), borderData: FlBorderData(show: false), barGroups: keys.asMap().entries.map((e) {
      return BarChartGroupData(x: e.key, barRods: [BarChartRodData(toY: _departmentCounts[e.value]!.toDouble(), color: Colors.teal, width: 16, borderRadius: BorderRadius.circular(4))]);
    }).toList()));
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending': return Colors.orange;
      case 'In Progress': return Colors.blue;
      case 'Resolved': return Colors.green;
      case 'Rejected': return Colors.red;
      default: return Colors.grey;
    }
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(elevation: 4, color: color.withOpacity(0.1), child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)), const SizedBox(height: 4), Text(label, style: TextStyle(fontSize: 14, color: color.withOpacity(0.8)))])));
  }
}
