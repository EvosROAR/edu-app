import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course_model.dart';
import '../../models/lesson_model.dart';
import '../../models/exercise_model.dart';
import '../../services/auth_service.dart';
import '../../services/progress_service.dart';
import '../../services/streak_service.dart';
import '../../services/network_status_service.dart';
import '../../services/locale_service.dart';
import '../../utils/firestore_errors.dart';
import '../../widgets/exercise_widgets/multiple_choice_widget.dart';
import '../../widgets/exercise_widgets/fill_blank_widget.dart';
import 'exercise_complete_screen.dart';

/// Steps a learner through every exercise in a lesson, one at a time.
/// Each exercise is auto-graded on submit and the result is written
/// immediately to Firestore via ProgressService — that write is what the
/// website will see appear in real time.
class ExerciseScreen extends StatefulWidget {
  final Course course;
  final Lesson lesson;
  final List<Exercise> exercises;
  final int totalLessonsInCourse;

  const ExerciseScreen({
    super.key,
    required this.course,
    required this.lesson,
    required this.exercises,
    required this.totalLessonsInCourse,
  });

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  int _current = 0;
  bool _submitted = false;
  bool? _wasCorrect;
  int _sessionScore = 0;
  int _sessionCorrectCount = 0;

  Exercise get _exercise => widget.exercises[_current];

  Future<void> _handleSubmit(String answer) async {
    final l10n = context.read<LocaleService>().l10n;
    if (context.read<NetworkStatusService>().isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.offlineSubmitDisabled)),
      );
      return;
    }

    final lang = context.read<LocaleService>().language;
    final correct = _exercise.grade(answer, lang);
    setState(() {
      _submitted = true;
      _wasCorrect = correct;
      if (correct) {
        _sessionScore += _exercise.points;
        _sessionCorrectCount++;
      }
    });

    final uid = context.read<AuthService>().currentUser!.uid;
    final progress = context.read<ProgressService>();
    final streak = context.read<StreakService>();
    final displayName = context.read<AuthService>().currentUser?.displayName;
    try {
      await progress.recordExerciseResult(
            uid: uid,
            courseId: widget.course.id,
            lessonId: widget.lesson.id,
            exerciseId: _exercise.id,
            correct: correct,
            points: _exercise.points,
            totalLessonsInCourse: widget.totalLessonsInCourse,
          );
      await streak.recordActivityToday(uid, displayName: displayName);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isOfflineFirestoreError(e) ? l10n.offlineWriteFailed : l10n.loadError,
          ),
        ),
      );
    }
  }

  void _next() {
    if (_current == widget.exercises.length - 1) {
      _showSummary();
      return;
    }
    setState(() {
      _current++;
      _submitted = false;
      _wasCorrect = null;
    });
  }

  void _showSummary() {
    final lang = context.read<LocaleService>().language;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ExerciseCompleteScreen(
          sessionScore: _sessionScore,
          correctCount: _sessionCorrectCount,
          totalCount: widget.exercises.length,
          lessonTitle: widget.lesson.title.forLanguage(lang),
          courseTitle: widget.course.title.forLanguage(lang),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progress = (_current + 1) / widget.exercises.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.exerciseOf(_current + 1, widget.exercises.length)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: progress, minHeight: 6),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: SingleChildScrollView(
                child: _buildExerciseWidget(),
              ),
            ),
            if (_submitted)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: ElevatedButton(
                  onPressed: _next,
                  child: Text(
                    _current == widget.exercises.length - 1
                        ? l10n.finish
                        : l10n.nextExercise,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseWidget() {
    final submitEnabled = !context.watch<NetworkStatusService>().isOffline;
    switch (_exercise.type) {
      case ExerciseType.multipleChoice:
      case ExerciseType.trueFalse:
        return MultipleChoiceWidget(
          key: ValueKey(_exercise.id),
          exercise: _exercise,
          submitted: _submitted,
          wasCorrect: _wasCorrect,
          submitEnabled: submitEnabled,
          onSubmit: _handleSubmit,
        );
      case ExerciseType.fillBlank:
        return FillBlankWidget(
          key: ValueKey(_exercise.id),
          exercise: _exercise,
          submitted: _submitted,
          wasCorrect: _wasCorrect,
          submitEnabled: submitEnabled,
          onSubmit: _handleSubmit,
        );
    }
  }
}
