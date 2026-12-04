import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SystemReportsScreen extends StatelessWidget {
  const SystemReportsScreen({super.key});

  final Color primary = const Color(0xFF2563EB);

  Widget _reportCard(String title, Stream<int> stream, IconData icon) {
    return StreamBuilder<int>(
      stream: stream,
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;

        return Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: primary, size: 28),
                const SizedBox(height: 16),
                Text(
                  snapshot.hasError ? 'Error' : '$count',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(title),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'System Reports',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text('Live overview of your hostel management system.'),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth > 750 ? 3 : 2;

              return GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _reportCard(
                    'Total Hostels',
                    db
                        .collection('hostels')
                        .snapshots()
                        .map((s) => s.docs.length),
                    Icons.apartment,
                  ),
                  _reportCard(
                    'Total Owners',
                    db
                        .collection('owners')
                        .snapshots()
                        .map((s) => s.docs.length),
                    Icons.people,
                  ),
                  _reportCard(
                    'Total Users',
                    db
                        .collection('users')
                        .snapshots()
                        .map((s) => s.docs.length),
                    Icons.person,
                  ),
                  _reportCard(
                    'Active Hostels',
                    db
                        .collection('hostels')
                        .where('status', isEqualTo: 'active')
                        .snapshots()
                        .map((s) => s.docs.length),
                    Icons.check_circle_outline,
                  ),
                  _reportCard(
                    'Active Owners',
                    db
                        .collection('owners')
                        .where('status', isEqualTo: 'active')
                        .snapshots()
                        .map((s) => s.docs.length),
                    Icons.verified_user_outlined,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
