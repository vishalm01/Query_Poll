import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NavigationDrawerWidget extends StatelessWidget {
  final String studentUid;

  const NavigationDrawerWidget({super.key, required this.studentUid});

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;
    final auth = FirebaseAuth.instance;

    return Drawer(
      child: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: firestore.collection('students').doc(studentUid).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final userData = snapshot.data!.data() as Map<String, dynamic>?;
            if (userData == null) {
              return const Center(child: Text("No student data found."));
            }

            final enrolledCourses = List<String>.from(userData['enrolledCourses'] ?? []);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha((0.15* 255).round()), // white background
                  ),
                  child: Text(
                    "QUERY POLL",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      foreground: Paint()
                        ..shader = const LinearGradient(
                          colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Menu Items
                ListTile(
                  leading: const Icon(Icons.class_, color: Colors.blueAccent),
                  title: const Text("Classes", style: TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.info, color: Colors.blueAccent),
                  title: const Text("Queries", style: TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () {},
                ),
                ListTile(
                  leading: const Icon(Icons.help, color: Colors.blueAccent),
                  title: const Text("Help", style: TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () {},
                ),
                const Divider(),

                // Enrolled Courses
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    "Enrolled Courses",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                Expanded(
                  child: enrolledCourses.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0),
                          child: Text("No courses enrolled"),
                        )
                      : ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: enrolledCourses.map((courseId) {
                            return FutureBuilder<DocumentSnapshot>(
                              future: firestore.collection('courses').doc(courseId).get(),
                              builder: (context, courseSnapshot) {
                                String courseTitle = courseId;
                                if (courseSnapshot.hasData && courseSnapshot.data!.exists) {
                                  final data = courseSnapshot.data!.data() as Map<String, dynamic>?;
                                  courseTitle = data?['title'] ?? courseId;
                                }

                                return Container(
                                  margin: const EdgeInsets.symmetric(vertical: 6),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withAlpha((0.15* 255).round()),
                                          borderRadius: BorderRadius.circular(15),
                                          border: Border.all(
                                              color: Colors.white.withAlpha((0.2* 255).round())),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withAlpha((0.05* 255).round()),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: ListTile(
                                          title: Text(
                                            courseTitle,
                                            style: const TextStyle(
                                                color: Colors.black87,
                                                fontWeight: FontWeight.w600),
                                          ),
                                          onTap: () {
                                            Navigator.pushNamed(
                                              context,
                                              '/studentPoll',
                                              arguments: {
                                                'courseId': courseId,
                                                'studentUid': studentUid,
                                              },
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          }).toList(),
                        ),
                ),

                const Divider(),

                // Logout
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text("Logout", style: TextStyle(color: Colors.red)),
                  onTap: () async {
                    await auth.signOut();
                    if (!context.mounted) return;
                    Navigator.pushNamedAndRemoveUntil(
                        context, '/login', (route) => false);
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
