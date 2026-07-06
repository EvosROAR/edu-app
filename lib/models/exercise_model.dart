import 'package:cloud_firestore/cloud_firestore.dart';
import '../l10n/app_localizations.dart';
import 'localized_string.dart';

/// Supported auto-graded exercise types. Add new types here and in
/// widgets/exercise_widgets/ as needed — the ExerciseScreen dispatches
/// on this enum, so adding a type only touches two files.
enum ExerciseType { multipleChoice, trueFalse, fillBlank }

ExerciseType exerciseTypeFromString(String value) {
  switch (value) {
    case 'trueFalse':
      return ExerciseType.trueFalse;
    case 'fillBlank':
      return ExerciseType.fillBlank;
    default:
      return ExerciseType.multipleChoice;
  }
}

/// Firestore document shape:
/// ```
/// courses/{courseId}/lessons/{lessonId}/exercises/{exerciseId}
///   type: 'multipleChoice' | 'trueFalse' | 'fillBlank'
///   question: { id: string, en: string }
///   options: { id: string[], en: string[] }
///   correctAnswer: { id: string, en: string }
///   explanation: { id: string, en: string }
///   points: number
///   order: number
/// ```
///
/// Grading is intentionally simple and deterministic (string equality after
/// normalization) so it can run fully offline on-device with no server
/// round-trip. If you need free-text/NLP grading later, add a `manualReview`
/// flag and route those to a moderation queue instead of changing this model.
class Exercise {
  final String id;
  final String lessonId;
  final ExerciseType type;
  final LocalizedString question;
  final LocalizedStringList options;
  final LocalizedString correctAnswer;
  final LocalizedString explanation;
  final int points;
  final int order;

  Exercise({
    required this.id,
    required this.lessonId,
    required this.type,
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    required this.points,
    required this.order,
  });

  factory Exercise.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String lessonId,
  ) {
    final data = doc.data() ?? {};
    return Exercise(
      id: doc.id,
      lessonId: lessonId,
      type: exerciseTypeFromString(data['type'] ?? 'multipleChoice'),
      question: LocalizedString.fromFirestore(data['question']),
      options: LocalizedStringList.fromFirestore(data['options']),
      correctAnswer: LocalizedString.fromFirestore(data['correctAnswer']),
      explanation: LocalizedString.fromFirestore(data['explanation']),
      points: (data['points'] ?? 10) as int,
      order: (data['order'] ?? 0) as int,
    );
  }

  /// Normalizes and compares the learner's answer to the stored key for
  /// the active UI language.
  bool grade(String submittedAnswer, AppLanguage lang) {
    final a = submittedAnswer.trim().toLowerCase();
    final b = correctAnswer.forLanguage(lang).trim().toLowerCase();
    return a == b;
  }
}
