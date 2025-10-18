// lib/services/poll_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';

class PollService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Hash userId to keep vote anonymous but unique
  String _hashUserId(String userId) {
    final bytes = utf8.encode(userId);
    return sha256.convert(bytes).toString();
  }

  /// Create new poll (Admin only)
  Future<void> createPoll(String question, List<String> options) async {
    await _db.collection("polls").add({
      "question": question,
      "options": options,
      "createdBy": _auth.currentUser?.uid ?? "unknown",
      "createdAt": FieldValue.serverTimestamp(),
      "isActive": true,
      "allowComments": true,
    });
  }

  /// Cast vote (one vote per student)
  Future<void> castVote(String pollId, String selectedOption) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("Not logged in");

    final hashedId = _hashUserId(user.uid);

    final voteDoc = _db
        .collection("polls")
        .doc(pollId)
        .collection("votes")
        .doc(hashedId);

    final existing = await voteDoc.get();
    if (existing.exists) {
      throw Exception("Already voted");
    }

    await voteDoc.set({
      "voterIdHash": hashedId,
      "selectedOption": selectedOption,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  /// Add anonymous comment
  Future<void> addComment(String pollId, String comment) async {
    await _db.collection("polls").doc(pollId).collection("comments").add({
      "commentText": comment,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  /// Get live poll results
  Stream<Map<String, int>> getPollResults(String pollId) {
    return _db
        .collection("polls")
        .doc(pollId)
        .collection("votes")
        .snapshots()
        .map((snapshot) {
      final counts = <String, int>{};
      for (var doc in snapshot.docs) {
        final option = doc["selectedOption"];
        counts[option] = (counts[option] ?? 0) + 1;
      }
      return counts;
    });
  }
}
