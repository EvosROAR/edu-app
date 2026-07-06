import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/localized_string.dart';

/// Everything the in-app admin tool needs to write content. Read access
/// for normal browsing still goes through FirestoreService — this service
/// is only for the create/update/delete side, gated by Firestore rules
/// (`isAdmin()` — see firestore.rules) so it's safe even though it's
/// bundled in the same app binary as the learner-facing screens.
class AdminService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Whether the given uid has an `admins/{uid}` document. Promote a user
  /// to admin by creating that document manually in the Firebase Console
  /// — there is intentionally no in-app way to do this.
  Stream<bool> watchIsAdmin(String uid) {
    return _db.collection('admins').doc(uid).snapshots().map((d) => d.exists);
  }

  // ---------------- Tracks ----------------

  Future<void> createTrack({
    required String id,
    required LocalizedString title,
    required LocalizedString description,
    required String iconName,
    required int order,
  }) {
    return _db.collection('tracks').doc(id).set({
      'title': title.toMap(),
      'description': description.toMap(),
      'iconName': iconName,
      'order': order,
    });
  }

  Future<void> deleteTrack(String id) => _db.collection('tracks').doc(id).delete();

  // ---------------- Courses ----------------

  Future<void> saveCourse({
    required String id,
    required LocalizedString title,
    required LocalizedString description,
    required String thumbnailUrl,
    required List<String> tags,
    required String trackId,
    required String language,
    required int order,
    required bool published,
    int lessonCount = 0,
  }) {
    return _db.collection('courses').doc(id).set({
      'title': title.toMap(),
      'description': description.toMap(),
      'thumbnailUrl': thumbnailUrl,
      'tags': tags,
      'trackId': trackId,
      'language': language,
      'order': order,
      'published': published,
      'lessonCount': lessonCount,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteCourse(String id) async {
    final courseRef = _db.collection('courses').doc(id);
    final lessonsSnap = await courseRef.collection('lessons').get();

    for (final lessonDoc in lessonsSnap.docs) {
      final exercisesSnap = await lessonDoc.reference.collection('exercises').get();
      for (final exerciseDoc in exercisesSnap.docs) {
        await exerciseDoc.reference.delete();
      }
      await lessonDoc.reference.delete();
    }

    await courseRef.delete();
  }

  // ---------------- Lessons ----------------

  Future<void> saveLesson({
    required String courseId,
    required String lessonId,
    required LocalizedString title,
    required LocalizedString contentMarkdown,
    String? videoUrl,
    required int order,
    int exerciseCount = 0,
  }) {
    return _db
        .collection('courses')
        .doc(courseId)
        .collection('lessons')
        .doc(lessonId)
        .set({
      'title': title.toMap(),
      'contentMarkdown': contentMarkdown.toMap(),
      'videoUrl': videoUrl,
      'order': order,
      'exerciseCount': exerciseCount,
    }, SetOptions(merge: true));
  }

  Future<void> deleteLesson(String courseId, String lessonId) async {
    final lessonRef = _db
        .collection('courses')
        .doc(courseId)
        .collection('lessons')
        .doc(lessonId);
    final exercisesSnap = await lessonRef.collection('exercises').get();
    for (final exerciseDoc in exercisesSnap.docs) {
      await exerciseDoc.reference.delete();
    }
    await lessonRef.delete();
  }

  /// Keeps the denormalized `lessonCount` on the parent course accurate.
  /// Call after adding/removing a lesson.
  Future<void> recountLessons(String courseId) async {
    final snap = await _db
        .collection('courses')
        .doc(courseId)
        .collection('lessons')
        .get();
    await _db.collection('courses').doc(courseId).update({
      'lessonCount': snap.docs.length,
    });
  }

  // ---------------- Exercises ----------------

  Future<void> saveExercise({
    required String courseId,
    required String lessonId,
    required String exerciseId,
    required String type,
    required LocalizedString question,
    required LocalizedStringList options,
    required LocalizedString correctAnswer,
    required LocalizedString explanation,
    required int points,
    required int order,
  }) {
    return _db
        .collection('courses')
        .doc(courseId)
        .collection('lessons')
        .doc(lessonId)
        .collection('exercises')
        .doc(exerciseId)
        .set({
      'type': type,
      'question': question.toMap(),
      'options': options.toMap(),
      'correctAnswer': correctAnswer.toMap(),
      'explanation': explanation.toMap(),
      'points': points,
      'order': order,
    }, SetOptions(merge: true));
  }

  Future<void> deleteExercise(String courseId, String lessonId, String exerciseId) {
    return _db
        .collection('courses')
        .doc(courseId)
        .collection('lessons')
        .doc(lessonId)
        .collection('exercises')
        .doc(exerciseId)
        .delete();
  }

  /// Keeps the denormalized `exerciseCount` on the parent lesson accurate.
  Future<void> recountExercises(String courseId, String lessonId) async {
    final snap = await _db
        .collection('courses')
        .doc(courseId)
        .collection('lessons')
        .doc(lessonId)
        .collection('exercises')
        .get();
    await _db
        .collection('courses')
        .doc(courseId)
        .collection('lessons')
        .doc(lessonId)
        .update({'exerciseCount': snap.docs.length});
  }
}
