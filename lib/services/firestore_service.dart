import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants.dart';
import '../models/course_model.dart';
import '../models/lesson_model.dart';
import '../models/exercise_model.dart';
import '../models/track_model.dart';

/// All read access to course content lives here. Every method returns a
/// Stream where practical so screens using StreamBuilder update live if
/// content is edited from a CMS/admin panel on the website side.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Track>> watchTracks() {
    return _db
        .collection('tracks')
        .orderBy('order')
        .snapshots()
        .map((snap) => snap.docs.map(Track.fromFirestore).toList());
  }

  Stream<List<Course>> watchPublishedCourses() {
    return _db
        .collection(FirestoreCollections.courses)
        .where('published', isEqualTo: true)
        .orderBy('order')
        .snapshots()
        .map((snap) => snap.docs.map(Course.fromFirestore).toList());
  }

  /// Courses belonging to a single track, sorted by their sequence order.
  /// This ordering is also what CourseListScreen uses to decide which
  /// course is "next" and which ones are still locked.
  Stream<List<Course>> watchCoursesForTrack(String trackId) {
    return _db
        .collection(FirestoreCollections.courses)
        .where('published', isEqualTo: true)
        .where('trackId', isEqualTo: trackId)
        .orderBy('order')
        .snapshots()
        .map((snap) => snap.docs.map(Course.fromFirestore).toList());
  }

  /// All courses (including drafts) — admin CMS; filtered by track in UI.
  Stream<List<Course>> watchAllCourses() {
    return _db.collection(FirestoreCollections.courses).snapshots().map((snap) {
      final courses = snap.docs.map(Course.fromFirestore).toList();
      courses.sort((a, b) => a.order.compareTo(b.order));
      return courses;
    });
  }

  /// All courses in a track (including drafts) — admin CMS only.
  /// Prefer [watchAllCourses] + client filter to avoid composite-index gaps.
  Stream<List<Course>> watchAllCoursesForTrack(String trackId) {
    return watchAllCourses().map(
      (courses) => courses.where((c) => c.trackId == trackId).toList(),
    );
  }

  Stream<List<Lesson>> watchLessons(String courseId) {
    return _db
        .collection(FirestoreCollections.courses)
        .doc(courseId)
        .collection(FirestoreCollections.lessons)
        .orderBy('order')
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Lesson.fromFirestore(d, courseId)).toList());
  }

  Stream<List<Exercise>> watchExercises(String courseId, String lessonId) {
    return _db
        .collection(FirestoreCollections.courses)
        .doc(courseId)
        .collection(FirestoreCollections.lessons)
        .doc(lessonId)
        .collection(FirestoreCollections.exercises)
        .orderBy('order')
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => Exercise.fromFirestore(d, lessonId)).toList());
  }

  Future<Course> getCourse(String courseId) async {
    final doc = await _db
        .collection(FirestoreCollections.courses)
        .doc(courseId)
        .get();
    return Course.fromFirestore(doc);
  }

  Future<Lesson?> getLesson(String courseId, String lessonId) async {
    final doc = await _db
        .collection(FirestoreCollections.courses)
        .doc(courseId)
        .collection(FirestoreCollections.lessons)
        .doc(lessonId)
        .get();
    if (!doc.exists) return null;
    return Lesson.fromFirestore(doc, courseId);
  }
}
