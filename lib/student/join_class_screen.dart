import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class JoinClassScreen extends StatefulWidget {
  const JoinClassScreen({super.key});

  @override
  State<JoinClassScreen> createState() => _JoinClassScreenState();
}

class _JoinClassScreenState extends State<JoinClassScreen> {
  final TextEditingController classCodeCtrl = TextEditingController();
  bool loading = false;

  final firestore = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;

  Future<void> joinClass() async {
    final classCode = classCodeCtrl.text.trim();

    if (classCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a class code.")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final courseDoc = await firestore.collection('courses').doc(classCode).get();

      if (!courseDoc.exists) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Course not found.")),
        );
        return;
      }

      final user = auth.currentUser;
      if (user == null) throw Exception("User not logged in.");

      final studentRef = firestore.collection('students').doc(user.uid);
      final studentSnapshot = await studentRef.get();
      final enrolledCourses = List<String>.from(studentSnapshot.data()?['enrolledCourses'] ?? []);

      if (enrolledCourses.contains(classCode)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Already enrolled in this course.")),
        );
        return;
      }

      await studentRef.update({
        'enrolledCourses': FieldValue.arrayUnion([classCode])
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Joined course successfully!")),
      );
      if (!mounted) return;
      Navigator.pop(context, classCode);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const double cardHeight = 60;
    const double borderRadius = 20;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),
      appBar: AppBar(
        title: const Text("Join Class", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  height: cardHeight,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha((0.15* 255).round()),
                    borderRadius: BorderRadius.circular(borderRadius),
                    border: Border.all(color: Colors.white.withAlpha((0.2* 255).round())),
                  ),
                  child: TextField(
                    controller: classCodeCtrl,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                    decoration: const InputDecoration(
                      hintText: "Enter Class Code",
                      hintStyle: TextStyle(color: Colors.white),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "To sign in with a class code:",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text("• Use an authorized account", style: TextStyle(color: Colors.white)),
            ),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text("• Use a class code with 6–8 letters or numbers, no spaces or symbols", style: TextStyle(color: Colors.white)),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : joinClass,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(borderRadius),
                  ),
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                ),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                    ),
                    borderRadius: BorderRadius.circular(borderRadius),
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    height: 55,
                    child: loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "JOIN CLASS",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,color: Colors.white),
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
