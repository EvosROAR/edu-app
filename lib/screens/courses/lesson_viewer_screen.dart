import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/course_model.dart';
import '../../models/lesson_model.dart';
import '../../models/exercise_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/progress_service.dart';
import '../../services/locale_service.dart';
import '../../utils/firestore_errors.dart';
import '../exercise/exercise_screen.dart';

class LessonViewerScreen extends StatefulWidget {
  final Course course;
  final Lesson lesson;
  final int totalLessonsInCourse;

  const LessonViewerScreen({
    super.key,
    required this.course,
    required this.lesson,
    required this.totalLessonsInCourse,
  });

  @override
  State<LessonViewerScreen> createState() => _LessonViewerScreenState();
}

class _LessonViewerScreenState extends State<LessonViewerScreen> {
  @override
  void initState() {
    super.initState();
    _markOpened();
  }

  Future<void> _markOpened() async {
    final uid = context.read<AuthService>().currentUser!.uid;
    try {
      await context.read<ProgressService>().markLessonOpened(
            uid: uid,
            courseId: widget.course.id,
            lessonId: widget.lesson.id,
          );
    } catch (e) {
      if (!mounted) return;
      final l10n = context.read<LocaleService>().l10n;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isOfflineFirestoreError(e) ? l10n.offlineWriteFailed : l10n.loadError,
          ),
        ),
      );
    }
  }

  Future<void> _openVideo(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.videoOpenFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    final l10n = context.l10n;
    final lang = context.contentLang;
    final videoUrl = widget.lesson.videoUrl;

    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.title.forLanguage(lang))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (videoUrl != null && videoUrl.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.play_circle_fill, size: 36),
                  title: Text(l10n.videoLessonOpen),
                  subtitle: Text(
                    videoUrl,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => _openVideo(videoUrl),
                ),
              ),
            ),
          MarkdownBody(data: widget.lesson.contentMarkdown.forLanguage(lang)),
          const SizedBox(height: 24),
          StreamBuilder<List<Exercise>>(
            stream: firestore.watchExercises(widget.course.id, widget.lesson.id),
            builder: (context, snap) {
              if (!snap.hasData) return const SizedBox.shrink();
              final exercises = snap.data!;
              if (exercises.isEmpty) return const SizedBox.shrink();

              return Semantics(
                button: true,
                label: '${l10n.startExercises}, ${exercises.length}',
                child: FilledButton.icon(
                  icon: const Icon(Icons.edit_note),
                  label: Text('${l10n.startExercises} (${exercises.length})'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ExerciseScreen(
                        course: widget.course,
                        lesson: widget.lesson,
                        exercises: exercises,
                        totalLessonsInCourse: widget.totalLessonsInCourse,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
