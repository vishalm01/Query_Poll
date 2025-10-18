import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditPollScreen extends StatefulWidget {
  final String courseCode;
  final String pollId;
  final Map<String, dynamic> pollData;

  const EditPollScreen({
    super.key,
    required this.courseCode,
    required this.pollId,
    required this.pollData,
  });

  @override
  State<EditPollScreen> createState() => _EditPollScreenState();
}

class _EditPollScreenState extends State<EditPollScreen> {
  late TextEditingController questionCtrl;
  late List<TextEditingController> optionCtrls;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    questionCtrl = TextEditingController(
      text: widget.pollData['question'] ?? '',
    );
    final options = widget.pollData['options'] != null
        ? List<String>.from(widget.pollData['options'])
        : <String>['', ''];
    optionCtrls = options.map((o) => TextEditingController(text: o)).toList();
  }

  @override
  void dispose() {
    questionCtrl.dispose();
    for (var c in optionCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void addOption() {
    setState(() {
      optionCtrls.add(TextEditingController());
    });
  }

  void removeOption(int index) {
    if (optionCtrls.length > 2) {
      setState(() {
        optionCtrls.removeAt(index);
      });
    }
  }

  Future<void> savePoll() async {
    final question = questionCtrl.text.trim();
    final options = optionCtrls
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (question.isEmpty || options.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Enter question and at least two options"),
        ),
      );
      return;
    }

    setState(() => saving = true);

    try {
      await FirebaseFirestore.instance
          .collection('courses')
          .doc(widget.courseCode)
          .collection('polls')
          .doc(widget.pollId)
          .update({
            'question': question,
            'options': options,
            'updatedAt': FieldValue.serverTimestamp(),
          });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Poll updated successfully")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
    } finally {
      setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const double cardHeight = 60;
    const double borderRadius = 16;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Edit Poll",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: Container(
        color: const Color(0xFF1E1E2C),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Question card
            ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  height: cardHeight,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha((0.15 * 255).round()), // translucent background
                    borderRadius: BorderRadius.circular(borderRadius),
                    border: Border.all(
                      color: Colors.white.withAlpha((0.15 * 255).round()),
                    ),
                  ),
                  alignment: Alignment.centerLeft,
                  child: TextField(
                    controller: questionCtrl,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(
                      hintText: "Poll Question",
                      hintStyle: TextStyle(color: Colors.white70),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Options List
            Expanded(
              child: ListView.builder(
                itemCount: optionCtrls.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(borderRadius),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          height: cardHeight,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha((0.15 * 255).round()),
                            borderRadius: BorderRadius.circular(borderRadius),
                            border: Border.all(
                              color: Colors.white.withAlpha((0.2 * 255).round()),
                            ),
                          ),
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: optionCtrls[index],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: "Option ${index + 1}",
                                    hintStyle: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                              if (optionCtrls.length > 2)
                                IconButton(
                                  onPressed: () => removeOption(index),
                                  icon: const Icon(
                                    Icons.remove_circle,
                                    color: Colors.redAccent,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Add Option
            TextButton.icon(
              onPressed: addOption,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                "Add Option",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
            const SizedBox(height: 12),

            // Save Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF11998E),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
              ),
              onPressed: saving ? null : savePoll,
              child: saving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      "Save Poll",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
