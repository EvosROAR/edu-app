import 'package:cloud_firestore/cloud_firestore.dart';

/// Public streak row shown on the leaderboard (`leaderboard/{uid}`).
class LeaderboardEntry {
  final String uid;
  final String displayName;
  final int currentStreak;
  final int longestStreak;
  final String? lastActiveDate;

  const LeaderboardEntry({
    required this.uid,
    required this.displayName,
    required this.currentStreak,
    required this.longestStreak,
    this.lastActiveDate,
  });

  factory LeaderboardEntry.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return LeaderboardEntry(
      uid: doc.id,
      displayName: (data['displayName'] as String?)?.trim().isNotEmpty == true
          ? data['displayName'] as String
          : 'Learner',
      currentStreak: (data['currentStreak'] ?? 0) as int,
      longestStreak: (data['longestStreak'] ?? 0) as int,
      lastActiveDate: data['lastActiveDate'] as String?,
    );
  }
}

enum LeaderboardSort { currentStreak, longestStreak }
