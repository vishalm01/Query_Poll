import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'navigation_drawer.dart';
import 'join_class_screen.dart';

class StudentDashboard extends StatelessWidget {
  final String studentUid;

  const StudentDashboard({super.key, required this.studentUid});

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;

    // Different soft grey tones for cards
    final cardColors = [
      Colors.white.withAlpha((0.2* 255).round()),
      Colors.white.withAlpha((0.15* 255).round()),
      Colors.white.withAlpha((0.2* 255).round()),
      Colors.white.withAlpha((0.1* 255).round()),
      Colors.white.withAlpha((0.2* 255).round()),
      Colors.white.withAlpha((0.15* 255).round()),
    ];

    return Scaffold(
      // Gradient AppBar
      appBar: AppBar(
        title: const Text(
          "Student Dashboard",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 2,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: NavigationDrawerWidget(studentUid: studentUid),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1E1E2C),
              Color(0xFF1F1F2D),
              Color(0xFF202030),
              Color(0xFF212132),
              Color(0xFF222234),
              Color(0xFF232436),
              Color(0xFF252538),
              Color(0xFF26273A),
              Color(0xFF28283C),
              Color(0xFF29293E),
              Color(0xFF2A2A3F),
              Color(0xFF2C2C41),
            ],
            stops: [
              0.0, 0.08, 0.16, 0.24, 0.32, 0.40, 0.48, 0.56, 0.64, 0.72, 0.8, 1.0
            ],
          ),
        ),
        child: StreamBuilder<DocumentSnapshot>(
          stream: firestore.collection('students').doc(studentUid).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final studentData = snapshot.data!.data() as Map<String, dynamic>?;

            if (studentData == null) {
              return const Center(child: Text("No student data found.", style: TextStyle(color: Colors.white)));
            }

            final enrolledCourses = List<String>.from(studentData['enrolledCourses'] ?? []);

            if (enrolledCourses.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.school_outlined, size: 70, color: Colors.white70),
                    SizedBox(height: 16),
                    Text(
                      "You haven't enrolled in any courses yet.\nTap the '+' button below to join a class.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: enrolledCourses.length,
              itemBuilder: (context, index) {
                final courseId = enrolledCourses[index];
                final cardColor = cardColors[index % cardColors.length];

                return FutureBuilder<DocumentSnapshot>(
                  future: firestore.collection('courses').doc(courseId).get(),
                  builder: (context, courseSnapshot) {
                    if (!courseSnapshot.hasData) return const SizedBox.shrink();

                    final courseData = courseSnapshot.data!.data() as Map<String, dynamic>?;
                    final courseTitle = courseData?['title'] ?? courseId;
                    final facultyName = courseData?['facultyName'] ?? 'Unknown';

                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                          child: Container(
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withAlpha((0.2* 255).round())),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha((0.2* 255).round()),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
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
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        courseTitle,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "Faculty: $facultyName",
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.white70,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Course ID: $courseId",
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.white60,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: "Join a class",
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const JoinClassScreen()),
          );

          if (result is String && result.isNotEmpty) {
            final studentRef = firestore.collection('students').doc(studentUid);
            await studentRef.update({
              'enrolledCourses': FieldValue.arrayUnion([result]),
            });
          }
        },
      ),
    );
  }
}
