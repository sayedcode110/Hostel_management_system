import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SystemReportsScreen extends StatelessWidget {
  const SystemReportsScreen({super.key});

  static const Color primary = Color(0xFF2563EB);
  static const Color background = Color(0xFFF7F8FC);

  Widget _reportCard(String title, Stream<int> stream, IconData icon) {
    return StreamBuilder<int>(
      stream: stream,
      builder: (context, snapshot) {
        final isLoading =
            snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData;

        return Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: primary, size: 28),
                const SizedBox(height: 16),
                if (isLoading)
                  const SizedBox(
                    height: 32,
                    width: 32,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Text(
                    snapshot.hasError ? 'Error' : '${snapshot.data ?? 0}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                const SizedBox(height: 5),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (snapshot.hasError) ...[
                  const SizedBox(height: 5),
                  const Text(
                    'Unable to load data',
                    style: TextStyle(fontSize: 11, color: Colors.red),
                  ),
                ],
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

    // Hostels: archived records exclude honge.
    final totalHostelsStream = db.collection('hostels').snapshots().map((
      snapshot,
    ) {
      return snapshot.docs
          .where((doc) => doc.data()['archived'] != true)
          .length;
    });

    final activeHostelsStream = db
        .collection('hostels')
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .where((doc) => doc.data()['archived'] != true)
              .length;
        });

    // Owners users collection mein role = owner ke sath stored hain.
    final totalOwnersStream = db
        .collection('users')
        .where('role', isEqualTo: 'owner')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);

    final activeOwnersStream = db
        .collection('users')
        .where('role', isEqualTo: 'owner')
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);

    // Total accounts: users collection ke tamam records.
    final totalAccountsStream = db
        .collection('users')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);

    return Scaffold(
      backgroundColor: background,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'System Reports',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Live overview of your hostel management system.',
            style: TextStyle(color: Color(0xFF64748B)),
          ),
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
                childAspectRatio: constraints.maxWidth > 750 ? 1.6 : 1.3,
                children: [
                  _reportCard(
                    'Total Hostels',
                    totalHostelsStream,
                    Icons.apartment,
                  ),
                  _reportCard('Total Owners', totalOwnersStream, Icons.people),
                  _reportCard(
                    'Total Accounts',
                    totalAccountsStream,
                    Icons.person,
                  ),
                  _reportCard(
                    'Active Hostels',
                    activeHostelsStream,
                    Icons.check_circle_outline,
                  ),
                  _reportCard(
                    'Active Owners',
                    activeOwnersStream,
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
