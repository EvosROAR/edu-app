import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants.dart';
import '../models/leaderboard_entry.dart';
import '../utils/streak_utils.dart';

/// Public streak rankings — one doc per learner at `leaderboard/{uid}`.
class LeaderboardService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _ref(String uid) =>
      _db.collection(FirestoreCollections.leaderboard).doc(uid);

  Stream<List<LeaderboardEntry>> watchTop({
    LeaderboardSort sort = LeaderboardSort.currentStreak,
    int limit = 50,
  }) {
    final field = sort == LeaderboardSort.currentStreak
        ? 'currentStreak'
        : 'longestStreak';
    return _db
        .collection(FirestoreCollections.leaderboard)
        .orderBy(field, descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) => snap.docs.map(LeaderboardEntry.fromFirestore).toList());
  }

  /// Writes the learner's public row — called after streak updates and on login.
  Future<void> upsertFromUserDoc({
    required String uid,
    required String displayName,
    required int currentStreak,
    required int longestStreak,
    String? lastActiveDate,
  }) {
    return _ref(uid).set({
      'displayName': displayName.trim().isEmpty ? 'Learner' : displayName.trim(),
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      if (lastActiveDate != null) 'lastActiveDate': lastActiveDate,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Syncs leaderboard from `users/{uid}` (e.g. after login).
  Future<void> syncCurrentUser(String uid, {String? displayNameFallback}) async {
    final snap = await _db.collection(FirestoreCollections.users).doc(uid).get();
    final data = snap.data() ?? {};
    final name = (displayNameFallback?.trim().isNotEmpty == true
            ? displayNameFallback!
            : data['displayName'] as String?) ??
        'Learner';
    await upsertFromUserDoc(
      uid: uid,
      displayName: name,
      currentStreak: StreakUtils.effectiveCurrentStreak(data),
      longestStreak: (data['longestStreak'] ?? 0) as int,
      lastActiveDate: data['lastActiveDate'] as String?,
    );
  }
}
