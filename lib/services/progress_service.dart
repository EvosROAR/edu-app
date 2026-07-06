import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants.dart';
import '../utils/progress_utils.dart';
import '../models/localized_string.dart';
import '../models/progress_model.dart';

/// Reads/writes `progress/{uid}/courseProgress/{courseId}`.
///
/// SYNC MODEL (read this before wiring up the website side):
/// There is no push notification or custom sync server. Both the app and
/// the website talk to the SAME Firestore database. When the app calls
/// `watchCourseProgress`, it opens a realtime listener on that document.
/// If the website (using the Firebase JS SDK) writes to the same document
/// path, Firestore pushes the update to the app's listener typically within
/// a few hundred milliseconds, and vice versa. That's the entire mechanism —
/// consistency of the schema is doing all the work, not a special protocol.
///
/// For this to work your website must:
///   1. Use the same Firebase project (same firebaseConfig).
///   2. Write to `progress/{uid}/courseProgress/{courseId}` with the same
///      field names shown in models/progress_model.dart.
///   3. Use `set(..., { merge: true })` so it doesn't overwrite fields the
///      app wrote (and the app does the Dart equivalent, SetOptions(merge:true)).
class ProgressService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _progressDoc(
    String uid,
    String courseId,
  ) {
    return _db
        .collection(FirestoreCollections.progress)
        .doc(uid)
        .collection(FirestoreCollections.courseProgress)
        .doc(courseId);
  }

  Stream<CourseProgress> watchCourseProgress(String uid, String courseId) {
    return _progressDoc(uid, courseId).snapshots().map((doc) {
      if (!doc.exists) return CourseProgress.empty(courseId);
      return CourseProgress.fromFirestore(doc);
    });
  }

  Stream<List<CourseProgress>> watchAllCourseProgress(String uid) {
    return _db
        .collection(FirestoreCollections.progress)
        .doc(uid)
        .collection(FirestoreCollections.courseProgress)
        .snapshots()
        .map((snap) => snap.docs.map(CourseProgress.fromFirestore).toList());
  }

  /// Only returns progress for courses that still exist in Firestore.
  /// Orphaned docs (course deleted but progress left behind) are removed
  /// automatically so the profile doesn't show stale entries like "python 0%".
  Stream<List<CourseProgressEntry>> watchActiveCourseProgress(String uid) {
    return watchAllCourseProgress(uid).asyncMap((list) async {
      if (list.isEmpty) return <CourseProgressEntry>[];

      final ids = list.map((p) => p.courseId).toList();
      final titles = <String, LocalizedString>{};

      for (var i = 0; i < ids.length; i += 30) {
        final chunk = ids.sublist(i, math.min(i + 30, ids.length));
        final snap = await _db
            .collection(FirestoreCollections.courses)
            .where(FieldPath.documentId, whereIn: chunk)
            .get();
        for (final doc in snap.docs) {
          titles[doc.id] = LocalizedString.fromFirestore(doc.data()['title']);
        }
      }

      final active = <CourseProgressEntry>[];
      for (final p in list) {
        final title = titles[p.courseId];
        if (title == null) {
          await _progressDoc(uid, p.courseId).delete();
          continue;
        }
        active.add(CourseProgressEntry(progress: p, courseTitle: title));
      }
      return active;
    });
  }

  /// Most recently touched lesson across all active courses — powers the
  /// "Lanjutkan Belajar" card on the home screen.
  Stream<ContinueLearningInfo?> watchContinueLearning(String uid) {
    return watchActiveCourseProgress(uid).asyncMap((entries) async {
      final candidates = entries
          .where((e) => e.progress.lastLessonId.isNotEmpty)
          .toList();
      if (candidates.isEmpty) return null;

      candidates.sort((a, b) {
        final aTime = a.progress.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.progress.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });

      for (final entry in candidates) {
        final courseSnap =
            await _db.collection(FirestoreCollections.courses).doc(entry.progress.courseId).get();
        if (!courseSnap.exists || courseSnap.data()?['published'] != true) continue;

        final lessonSnap = await _db
            .collection(FirestoreCollections.courses)
            .doc(entry.progress.courseId)
            .collection(FirestoreCollections.lessons)
            .doc(entry.progress.lastLessonId)
            .get();
        if (!lessonSnap.exists) continue;

        final courseData = courseSnap.data()!;
        final lessonData = lessonSnap.data()!;

        return ContinueLearningInfo(
          courseId: entry.progress.courseId,
          courseTitle: entry.courseTitle,
          lessonId: entry.progress.lastLessonId,
          lessonTitle: LocalizedString.fromFirestore(lessonData['title']),
          percentComplete: entry.progress.percentComplete,
          totalLessonsInCourse: (courseData['lessonCount'] ?? 1) as int,
        );
      }
      return null;
    });
  }

  /// Call when a learner opens a lesson, so "continue where you left off"
  /// works even if they never finish an exercise.
  Future<void> markLessonOpened({
    required String uid,
    required String courseId,
    required String lessonId,
  }) {
    return _progressDoc(uid, courseId).set({
      'lastLessonId': lessonId,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Call when an exercise is auto-graded. Recomputes score and
  /// percentComplete and merges into the shared progress document.
  Future<void> recordExerciseResult({
    required String uid,
    required String courseId,
    required String lessonId,
    required String exerciseId,
    required bool correct,
    required int points,
    required int totalLessonsInCourse,
  }) async {
    final docRef = _progressDoc(uid, courseId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      final data = snap.data() ?? {};

      final completedExerciseIds =
          List<String>.from(data['completedExerciseIds'] ?? const []);
      final completedLessonIds =
          List<String>.from(data['completedLessonIds'] ?? const []);
      int score = (data['score'] ?? 0) as int;

      final alreadyCompleted = completedExerciseIds.contains(exerciseId);
      if (correct && !alreadyCompleted) {
        completedExerciseIds.add(exerciseId);
        score += points;
      }

      if (correct && !completedLessonIds.contains(lessonId)) {
        // Simplification: a lesson counts complete once at least one of its
        // exercises is answered correctly. If you want "all exercises in
        // the lesson must be correct", check against watchExercises(...)
        // length before adding here.
        completedLessonIds.add(lessonId);
      }

      final percent = coursePercentComplete(
        completedLessonIds.length,
        totalLessonsInCourse,
      );

      tx.set(
        docRef,
        {
          'lastLessonId': lessonId,
          'lastExerciseId': exerciseId,
          'completedExerciseIds': completedExerciseIds,
          'completedLessonIds': completedLessonIds,
          'score': score,
          'percentComplete': percent,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    });
  }
}
