/// Pure helpers for progress calculations — shared by [ProgressService] and tests.
double coursePercentComplete(int completedLessonCount, int totalLessons) {
  if (totalLessons <= 0) return 0.0;
  return (completedLessonCount / totalLessons) * 100;
}
