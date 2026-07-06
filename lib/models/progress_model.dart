import 'package:cloud_firestore/cloud_firestore.dart';
import 'localized_string.dart';

/// Firestore document shape — this is the document your WEBSITE must read
/// from and write to as well, so progress made in one place is visible in
/// the other the moment either client is online:
/// ```
/// progress/{uid}/courseProgress/{courseId}
///   lastLessonId: string
///   lastExerciseId: string?
///   completedLessonIds: string[]
///   completedExerciseIds: string[]
///   score: number              // sum of points earned
///   percentComplete: number    // 0-100, derived from lessonCount
///   updatedAt: timestamp
/// ```
///
/// Both the website and the app should write with `SetOptions(merge: true)`
/// (or the JS SDK's `{ merge: true }`) so partial updates from either side
/// never clobber the other side's fields.
class CourseProgress {
  final String courseId;
  final String lastLessonId;
  final String? lastExerciseId;
  final List<String> completedLessonIds;
  final List<String> completedExerciseIds;
  final int score;
  final double percentComplete;
  final DateTime? updatedAt;

  CourseProgress({
    required this.courseId,
    required this.lastLessonId,
    this.lastExerciseId,
    required this.completedLessonIds,
    required this.completedExerciseIds,
    required this.score,
    required this.percentComplete,
    this.updatedAt,
  });

  factory CourseProgress.empty(String courseId) => CourseProgress(
        courseId: courseId,
        lastLessonId: '',
        completedLessonIds: const [],
        completedExerciseIds: const [],
        score: 0,
        percentComplete: 0,
      );

  factory CourseProgress.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final ts = data['updatedAt'];
    return CourseProgress(
      courseId: doc.id,
      lastLessonId: data['lastLessonId'] ?? '',
      lastExerciseId: data['lastExerciseId'],
      completedLessonIds: List<String>.from(data['completedLessonIds'] ?? const []),
      completedExerciseIds: List<String>.from(data['completedExerciseIds'] ?? const []),
      score: (data['score'] ?? 0) as int,
      percentComplete: (data['percentComplete'] ?? 0).toDouble(),
      updatedAt: ts is Timestamp ? ts.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'lastLessonId': lastLessonId,
      'lastExerciseId': lastExerciseId,
      'completedLessonIds': completedLessonIds,
      'completedExerciseIds': completedExerciseIds,
      'score': score,
      'percentComplete': percentComplete,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

/// Progress joined with live course metadata — used by the profile screen
/// so we can hide (and auto-delete) progress for courses that no longer exist.
class CourseProgressEntry {
  final CourseProgress progress;
  final LocalizedString courseTitle;

  const CourseProgressEntry({
    required this.progress,
    required this.courseTitle,
  });
}

/// Snapshot for the "continue where you left off" card on the home screen.
class ContinueLearningInfo {
  final String courseId;
  final LocalizedString courseTitle;
  final String lessonId;
  final LocalizedString lessonTitle;
  final double percentComplete;
  final int totalLessonsInCourse;

  const ContinueLearningInfo({
    required this.courseId,
    required this.courseTitle,
    required this.lessonId,
    required this.lessonTitle,
    required this.percentComplete,
    required this.totalLessonsInCourse,
  });
}
