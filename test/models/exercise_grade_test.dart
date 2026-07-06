import 'package:edu_app/l10n/app_localizations.dart';
import 'package:edu_app/models/exercise_model.dart';
import 'package:edu_app/models/localized_string.dart';
import 'package:flutter_test/flutter_test.dart';

Exercise _exercise({required String correctId, String correctEn = ''}) {
  return Exercise(
    id: 'q1',
    lessonId: 'l1',
    type: ExerciseType.fillBlank,
    question: const LocalizedString(id: 'Q?', en: 'Q?'),
    options: const LocalizedStringList(),
    correctAnswer: LocalizedString(id: correctId, en: correctEn.isEmpty ? correctId : correctEn),
    explanation: const LocalizedString(id: '', en: ''),
    points: 10,
    order: 1,
  );
}

void main() {
  group('Exercise.grade', () {
    test('is case-insensitive and trims whitespace', () {
      final ex = _exercise(correctId: 'Jakarta');
      expect(ex.grade('  jakarta  ', AppLanguage.id), isTrue);
      expect(ex.grade('Bandung', AppLanguage.id), isFalse);
    });

    test('uses language-specific correct answer', () {
      final ex = _exercise(correctId: 'Benar', correctEn: 'True');
      expect(ex.grade('Benar', AppLanguage.id), isTrue);
      expect(ex.grade('True', AppLanguage.en), isTrue);
      expect(ex.grade('True', AppLanguage.id), isFalse);
    });
  });
}
