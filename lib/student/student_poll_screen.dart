import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StudentPollScreen extends StatefulWidget {
  final String courseId;
  final String studentUid;

  const StudentPollScreen({
    super.key,
    required this.courseId,
    required this.studentUid,
  });

  @override
  State<StudentPollScreen> createState() => _StudentPollScreenState();
}

class _StudentPollScreenState extends State<StudentPollScreen> {
  final firestore = FirebaseFirestore.instance;
  String courseTitle = "Course Polls";

  @override
  void initState() {
    super.initState();
    fetchCourseTitle();
  }

  Future<void> fetchCourseTitle() async {
    final doc = await firestore.collection('courses').doc(widget.courseId).get();
    if (doc.exists) {
      setState(() {
        courseTitle = doc.data()?['title'] ?? "Course Polls";
      });
    }
  }

  /// Dynamic voting: student can change vote anytime
  Future<void> _votePoll(String pollId, int selectedIndex, int totalOptions) async {
    final pollRef = firestore
        .collection('courses')
        .doc(widget.courseId)
        .collection('polls')
        .doc(pollId);

    await firestore.runTransaction((transaction) async {
      final freshSnap = await transaction.get(pollRef);
      if (!freshSnap.exists) return;

      final freshData = freshSnap.data() as Map<String, dynamic>;
      final freshVotes = List<int>.from(freshData['votes'] ?? List.filled(totalOptions, 0));
      final freshVotedStudents = Map<String, dynamic>.from(freshData['votedStudents'] ?? {});
      final previousVote = freshVotedStudents[widget.studentUid];

      // Decrease old vote count if student had voted before
      if (previousVote != null && previousVote != selectedIndex) {
        freshVotes[previousVote] = (freshVotes[previousVote] - 1).clamp(0, 999999);
      }

      // Update new vote
      freshVotes[selectedIndex] += 1;
      freshVotedStudents[widget.studentUid] = selectedIndex;

      transaction.update(pollRef, {
        'votes': freshVotes,
        'totalVotes': freshVotes.fold(0, (a, b) => a + b),
        'votedStudents': freshVotedStudents,
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2C),
      appBar: AppBar(
        title: Text(courseTitle),
        backgroundColor: Colors.blueAccent,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection('courses')
            .doc(widget.courseId)
            .collection('polls')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final polls = snapshot.data!.docs;

          if (polls.isEmpty) {
            return const Center(
              child: Text(
                "No polls available for this course.",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: polls.length,
            itemBuilder: (context, index) {
              final poll = polls[index].data() as Map<String, dynamic>;
              final pollId = polls[index].id;

              final options = List<String>.from(poll['options'] ?? []);
              final votes = List<int>.from(poll['votes'] ?? List.filled(options.length, 0));
              final totalVotes = votes.fold(0, (a, b) => a + b);
              final votedStudents = Map<String, dynamic>.from(poll['votedStudents'] ?? {});
              final studentVotedIndex = votedStudents[widget.studentUid];

              return Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha((0.25 * 255).round()),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withAlpha((0.15 * 255).round())),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha((0.2 * 255).round()),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            poll['question'] ?? '',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              shadows: [
                                Shadow(
                                  color: Colors.black26,
                                  offset: Offset(1, 1),
                                  blurRadius: 2,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          ...List.generate(options.length, (i) {
                            final voteCount = votes[i];
                            final percentage = totalVotes > 0
                                ? (voteCount / totalVotes * 100).toStringAsFixed(0)
                                : "0";

                            final isThisOptionVoted = studentVotedIndex == i;

                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              decoration: BoxDecoration(
                                color: isThisOptionVoted
                                    ? Colors.blueAccent.withAlpha((0.8 * 255).round())
                                    : Colors.white.withAlpha((0.05 * 255).round()),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.white.withAlpha((0.1 * 255).round())),
                              ),
                              child: Theme(
                                data: Theme.of(context).copyWith(
                                  unselectedWidgetColor: Colors.white70,
                                  radioTheme: RadioThemeData(
                                    fillColor: MaterialStateProperty.resolveWith<Color>(
                                      (states) {
                                        if (states.contains(MaterialState.selected)) {
                                          return Colors.white;
                                        }
                                        return Colors.white70;
                                      },
                                    ),
                                  ),
                                ),
                                child: RadioListTile<int>(
                                  value: i,
                                  groupValue: studentVotedIndex,
                                  onChanged: (value) async {
                                    if (value == null) return;
                                    await _votePoll(pollId, value, options.length);
                                  },
                                  title: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          options[i],
                                          style: TextStyle(
                                            color: isThisOptionVoted ? Colors.white : Colors.white70,
                                            fontWeight: isThisOptionVoted
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        "$voteCount votes ($percentage%)",
                                        style: const TextStyle(color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
