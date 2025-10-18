import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CreateCourseScreen extends StatefulWidget {
  final String facultyUid;

  const CreateCourseScreen({super.key, required this.facultyUid});

  @override
  State<CreateCourseScreen> createState() => _CreateCourseScreenState();
}

class _CreateCourseScreenState extends State<CreateCourseScreen> {
  final firestore = FirebaseFirestore.instance;
  final TextEditingController codeCtrl = TextEditingController();
  final TextEditingController titleCtrl = TextEditingController();
  bool loading = false;
  Map<String, dynamic>? facultyData;

  @override
  void initState() {
    super.initState();
    _loadFacultyDetails();
  }

  Future<void> _loadFacultyDetails() async {
    final doc = await firestore.collection('faculties').doc(widget.facultyUid).get();
    if (doc.exists) {
      setState(() => facultyData = doc.data());
    }
  }

  Future<void> _createCourse() async {
    final code = codeCtrl.text.trim();
    final title = titleCtrl.text.trim();

    if (code.isEmpty || title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    if (facultyData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Faculty data not found")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await firestore.collection('courses').doc(code).set({
        'code': code,
        'title': title,
        'facultyEmail': facultyData!['email'],
        'facultyName': facultyData!['name'],
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Add course code to faculty’s list
      await firestore.collection('faculties').doc(widget.facultyUid).update({
        'courses': FieldValue.arrayUnion([code])
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Course created successfully")),
      );

      Navigator.pop(context);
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
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create New Course"),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: facultyData == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  TextField(
                    controller: codeCtrl,
                    decoration: InputDecoration(
                      labelText: "Course Code (e.g. 22CSPH0)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: "Course Title (e.g. Cross Platform App Development)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  ListTile(
                    title: Text("Faculty Name: ${facultyData!['name']}"),
                    subtitle: Text("Email: ${facultyData!['email']}"),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: loading ? null : _createCourse,
                    child: loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Create Course"),
                  ),
                ],
              ),
      ),
    );
  }
}
