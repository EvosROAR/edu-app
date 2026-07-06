import 'package:edu_app/models/course_model.dart';
import 'package:edu_app/models/localized_string.dart';
import 'package:edu_app/models/progress_model.dart';
import 'package:edu_app/utils/course_unlock.dart';
import 'package:flutter_test/flutter_test.dart';

Course _course({required String id, required int order}) {
  return Course(
    id: id,
    title: LocalizedString(id: id, en: id),
    description: const LocalizedString(id: '', en: ''),
    thumbnailUrl: '',
    tags: const [],
    trackId: 'web',
    language: 'html',
    order: order,
    lessonCount: 1,
    published: true,
  );
}

void main() {
  group('isCourseLocked', () {
    final trackCourses = [
      _course(id: 'a', order: 1),
      _course(id: 'b', order: 2),
      _course(id: 'c', order: 3),
    ];

    test('first course is never locked', () {
      expect(
        isCourseLocked(
          course: trackCourses[0],
          trackCourses: trackCourses,
          percentComplete: 0,
          percentByCourseId: const {},
        ),
        isFalse,
      );
    });

    test('locks when a lower-order course is incomplete', () {
      expect(
        isCourseLocked(
          course: trackCourses[1],
          trackCourses: trackCourses,
          percentComplete: 0,
          percentByCourseId: const {'a': 50},
        ),
        isTrue,
      );
    });

    test('unlocks when all prerequisites are 100%', () {
      expect(
        isCourseLocked(
          course: trackCourses[2],
          trackCourses: trackCourses,
          percentComplete: 0,
          percentByCourseId: const {'a': 100, 'b': 100},
        ),
        isFalse,
      );
    });

    test('completed course stays unlocked even if new course is inserted above', () {
      expect(
        isCourseLocked(
          course: trackCourses[0],
          trackCourses: trackCourses,
          percentComplete: 100,
          percentByCourseId: const {'a': 100, 'b': 0},
        ),
        isFalse,
      );
    });
  });

  group('progressPercentMap', () {
    test('maps course ids to percent complete', () {
      final map = progressPercentMap([
        CourseProgress(
          courseId: 'x',
          lastLessonId: '',
          completedLessonIds: const [],
          completedExerciseIds: const [],
          score: 0,
          percentComplete: 42,
        ),
        CourseProgress(
          courseId: 'y',
          lastLessonId: '',
          completedLessonIds: const [],
          completedExerciseIds: const [],
          score: 0,
          percentComplete: 100,
        ),
      ]);
      expect(map['x'], 42);
      expect(map['y'], 100);
    });
  });
}
