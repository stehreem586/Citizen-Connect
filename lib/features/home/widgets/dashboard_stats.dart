import 'package:flutter/material.dart';
import '../../../core/widgets/scale_tap.dart';
import '../../../core/localization/app_localizations.dart';

class DashboardStats extends StatelessWidget {
  final List<Map<String, dynamic>> complaints;
  final Function(String?) onFilterSelected;
  final VoidCallback? onOverdueSelected; 
  final String? currentFilter;
  final bool isSelectionActive;
  final int overdueCount;
  final int categoryCount;
  final VoidCallback? onCategoryTap;
  final int departmentCount;
  final VoidCallback? onDepartmentTap;
  final bool showOverdue; 

  const DashboardStats({
    super.key,
    required this.complaints,
    required this.onFilterSelected,
    this.onOverdueSelected,
    this.currentFilter,
    this.isSelectionActive = true,
    this.overdueCount = 0,
    this.categoryCount = 0,
    this.onCategoryTap,
    this.departmentCount = 0,
    this.onDepartmentTap,
    this.showOverdue = true, 
  });

  bool _compareStatus(String? actual, String target) {
    if (actual == null) return false;
    final normalizedActual = actual.toLowerCase().replaceAll('_', ' ');
    final normalizedTarget = target.toLowerCase().replaceAll('_', ' ');
    return normalizedActual == normalizedTarget;
  }

  @override
  Widget build(BuildContext context) {
    int total = complaints.length;
    int pending = complaints.where((c) => _compareStatus(c['status'], 'Pending')).length;
    int inProgress = complaints.where((c) => _compareStatus(c['status'], 'In Progress')).length;
    int resolved = complaints.where((c) => _compareStatus(c['status'], 'Resolved')).length;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Wrap(
        spacing: 8.0,
        runSpacing: 8.0,
        alignment: WrapAlignment.center,
        children: [
          _StatCard(
            label: AppLocalizations.of(context)!.translate('total'),
            count: total,
            color: Colors.grey.shade700,
            isSelected: isSelectionActive && currentFilter == null,
            onTap: () => onFilterSelected(null),
          ),
          _StatCard(
            label: AppLocalizations.of(context)!.translate('pending'),
            count: pending,
            color: Colors.orange,
            isSelected: isSelectionActive && _compareStatus(currentFilter, 'Pending'),
            onTap: () => onFilterSelected('Pending'),
          ),
          _StatCard(
            label: AppLocalizations.of(context)!.translate('in_progress'),
            count: inProgress,
            color: Colors.blue,
            isSelected: isSelectionActive && _compareStatus(currentFilter, 'In Progress'),
            onTap: () => onFilterSelected('In Progress'),
          ),
          _StatCard(
            label: AppLocalizations.of(context)!.translate('resolved'),
            count: resolved,
            color: Colors.green,
            isSelected: isSelectionActive && _compareStatus(currentFilter, 'Resolved'),
            onTap: () => onFilterSelected('Resolved'),
          ),
          if (showOverdue)
            _StatCard(
              label: AppLocalizations.of(context)!.translate('overdue'),
              count: overdueCount,
              color: Colors.red,
              isSelected: false, 
              onTap: onOverdueSelected ?? () {},
            ),
          if (categoryCount > 0 || onCategoryTap != null)
             _StatCard(
              label: AppLocalizations.of(context)!.translate('categories'),
              count: categoryCount,
              color: Colors.purple,
              isSelected: false,
              onTap: onCategoryTap ?? () {},
            ),
          if (departmentCount > 0 || onDepartmentTap != null)
             _StatCard(
              label: AppLocalizations.of(context)!.translate('departments'),
              count: departmentCount,
              color: Colors.indigo,
              isSelected: false,
              onTap: onDepartmentTap ?? () {},
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatCard({
    required this.label,
    required this.count,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ScaleTap(
      onTap: onTap,
       child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: const BoxConstraints(minWidth: 100), 
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 2),
          boxShadow: isSelected
              ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min, 
          children: [
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 20, 
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center, 
              overflow: TextOverflow.ellipsis, 
              maxLines: 1, 
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.white : color,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
