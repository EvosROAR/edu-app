import '../models/course_model.dart';
import '../models/progress_model.dart';

/// Sequential unlock: a course is locked only when a lower-[order] course
/// is incomplete. Courses already at 100% stay open even if a new course
/// is inserted above them in the track.
bool isCourseLocked({
  required Course course,
  required List<Course> trackCourses,
  required double percentComplete,
  required Map<String, double> percentByCourseId,
}) {
  if (percentComplete >= 100) return false;

  final prerequisites =
      trackCourses.where((c) => c.order < course.order).toList();
  if (prerequisites.isEmpty) return false;

  return prerequisites.any(
    (c) => (percentByCourseId[c.id] ?? 0) < 100,
  );
}

Map<String, double> progressPercentMap(List<CourseProgress> progressList) {
  return {
    for (final p in progressList) p.courseId: p.percentComplete,
  };
}
