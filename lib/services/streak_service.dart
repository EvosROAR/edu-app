import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants.dart';
import '../utils/streak_utils.dart';
import 'leaderboard_service.dart';

/// Firestore document shape (extends the existing `users/{uid}` doc):
/// ```
/// users/{uid}
///   ...existing fields (email, displayName, createdAt)...
///   currentStreak: number     // consecutive days with at least one exercise attempt
///   longestStreak: number
///   lastActiveDate: string    // 'yyyy-MM-dd', in the DEVICE's local time
/// ```
///
/// Call [recordActivityToday] once per exercise submission (ExerciseScreen
/// already does this — see progress_service.dart usage). Streak logic runs
/// as a transaction so rapid repeated submissions in the same day don't
/// double-count.
class StreakService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final LeaderboardService _leaderboard;

  StreakService({LeaderboardService? leaderboard})
      : _leaderboard = leaderboard ?? LeaderboardService();

  Future<void> recordActivityToday(String uid, {String? displayName}) async {
    final docRef = _db.collection(FirestoreCollections.users).doc(uid);
    final today = StreakUtils.todayKey();
    final yesterday = StreakUtils.yesterdayKey();

    int currentStreak = 0;
    int longestStreak = 0;
    String name = displayName?.trim().isNotEmpty == true ? displayName!.trim() : 'Learner';

    await _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      final data = snap.data() ?? {};
      final lastActiveDate = data['lastActiveDate'] as String?;
      currentStreak = (data['currentStreak'] ?? 0) as int;
      longestStreak = (data['longestStreak'] ?? 0) as int;
      final storedName = (data['displayName'] as String?)?.trim();
      if (storedName != null && storedName.isNotEmpty) name = storedName;

      if (lastActiveDate == today) {
        return;
      } else if (lastActiveDate == yesterday) {
        currentStreak += 1;
      } else {
        currentStreak = 1;
      }

      if (currentStreak > longestStreak) longestStreak = currentStreak;

      tx.set(
        docRef,
        {
          'currentStreak': currentStreak,
          'longestStreak': longestStreak,
          'lastActiveDate': today,
        },
        SetOptions(merge: true),
      );
    });

    await _leaderboard.upsertFromUserDoc(
      uid: uid,
      displayName: name,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      lastActiveDate: today,
    );
  }

  Stream<int> watchCurrentStreak(String uid) {
    return _db
        .collection(FirestoreCollections.users)
        .doc(uid)
        .snapshots()
        .map((doc) => StreakUtils.effectiveCurrentStreak(doc.data() ?? {}));
  }
}
