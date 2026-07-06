import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course_model.dart';
import '../../models/lesson_model.dart';
import '../../models/progress_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/progress_service.dart';
import '../../services/locale_service.dart';
import '../../widgets/tech_badge.dart';
import '../../widgets/stream_error_view.dart';
import 'lesson_viewer_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final Course course;
  const CourseDetailScreen({super.key, required this.course});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  String _query = '';
  int _lessonsRetryKey = 0;

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    final progressService = context.read<ProgressService>();
    final uid = context.read<AuthService>().currentUser!.uid;
    final l10n = context.l10n;
    final lang = context.contentLang;

    return Scaffold(
      appBar: AppBar(title: Text(widget.course.title.forLanguage(lang))),
      body: StreamBuilder<List<Lesson>>(
        key: ValueKey(_lessonsRetryKey),
        stream: firestore.watchLessons(widget.course.id),
        builder: (context, lessonSnap) {
          if (lessonSnap.hasError) {
            return StreamErrorView(
              message: l10n.loadError,
              onRetry: () => setState(() => _lessonsRetryKey++),
            );
          }
          if (!lessonSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final lessons = lessonSnap.data!;
          final visibleLessons = _query.isEmpty
              ? lessons
              : lessons
                  .where((l) => l.title.matchesQuery(_query))
                  .toList();

          return StreamBuilder<CourseProgress>(
            stream: progressService.watchCourseProgress(uid, widget.course.id),
            builder: (context, progressSnap) {
              final completed =
                  progressSnap.data?.completedLessonIds ?? const <String>[];

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.course.language.isNotEmpty) ...[
                          TechBadgeWithLabel(language: widget.course.language),
                          const SizedBox(height: 12),
                        ],
                        Text(widget.course.description.forLanguage(lang),
                            style: Theme.of(context).textTheme.bodyLarge),
                        const SizedBox(height: 16),
                        TextField(
                          onChanged: (value) =>
                              setState(() => _query = value.trim().toLowerCase()),
                          decoration: InputDecoration(
                            hintText: l10n.searchLessons,
                            prefixIcon: const Icon(Icons.search),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: visibleLessons.isEmpty
                        ? Center(child: Text(l10n.noLessonMatch))
                        : ListView(
                            padding: const EdgeInsets.all(16),
                            children: visibleLessons.map((lesson) {
                              final isDone = completed.contains(lesson.id);
                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  leading: Icon(
                                    isDone
                                        ? Icons.check_circle
                                        : Icons.play_circle_outline,
                                    color: isDone
                                        ? Theme.of(context).colorScheme.primary
                                        : null,
                                  ),
                                  title: Text(lesson.title.forLanguage(lang)),
                                  subtitle: Text(l10n.exercisesCount(lesson.exerciseCount)),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => LessonViewerScreen(
                                        course: widget.course,
                                        lesson: lesson,
                                        totalLessonsInCourse: lessons.length,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
