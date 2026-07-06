import '../models/course_model.dart';
import '../models/lesson_model.dart';

/// Snapshot of where the learner left off — used by the home-screen
/// "Continue Learning" card.
class ContinueLearningInfo {
  final Course course;
  final Lesson lesson;
  final double percentComplete;

  const ContinueLearningInfo({
    required this.course,
    required this.lesson,
    required this.percentComplete,
  });
}
