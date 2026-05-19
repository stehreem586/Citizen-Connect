import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HowToFileScreen extends StatelessWidget {
  const HowToFileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('How to File a Complaint', 
                  style: TextStyle(color: Colors.white, shadows: [Shadow(color: Colors.black45, blurRadius: 5)])),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.help_outline, size: 80, color: Colors.white24),
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 30, 20, 10),
                child: Text(
                  'Follow these simple steps to report an issue effectively.',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ),
              _buildStep(
                context,
                index: 1,
                title: 'Start New Complaint',
                description: 'Open the side menu and tap "New Complaint" or click the "+" icon on your dashboard.',
                icon: Icons.add_circle_outline,
              ),
              _buildStep(
                context,
                index: 2,
                title: 'Describe the Issue',
                description: 'Select a category (e.g., Roads, Sanitation) and provide a clear title and description.',
                icon: Icons.edit_note,
              ),
              _buildStep(
                context,
                index: 3,
                title: 'Add Details & Location',
                description: 'Enter the specific address ensuring our team can find the spot easily.',
                icon: Icons.add_location_alt,
              ),
              _buildStep(
                context,
                index: 4,
                title: 'Submit & Track',
                description: 'Submit your report. You can track its progress (Pending → Resolved) from your dashboard.',
                icon: Icons.check_circle_outline,
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: ElevatedButton.icon(
                  onPressed: () => context.push('/new-complaint'),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Get Started Now'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Color(0xFF1B5E20),
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(BuildContext context, {required int index, required String title, required String description, required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.teal,
                child: Text('$index', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              if (index < 4) 
                Container(
                  height: 60,
                  width: 2,
                  color: Color(0xFF2E7D32),
                  margin: const EdgeInsets.only(top: 8),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Card(
              elevation: 4,
              shadowColor: Color(0xFF1B5E20).withOpacity(0.2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                         Icon(icon, color: Color(0xFF1B5E20), size: 28),
                         const SizedBox(width: 10),
                         Expanded(
                           child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                         ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(description, style: TextStyle(color: Colors.grey.shade700, height: 1.4)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
