import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/course_model.dart';
import '../../models/lesson_model.dart';
import '../../services/admin_service.dart';
import '../../services/firestore_service.dart';
import '../../services/locale_service.dart';
import 'admin_gate.dart';
import 'exercise_list_screen.dart';
import 'lesson_form_screen.dart';

class LessonListScreen extends StatelessWidget {
  final Course course;
  const LessonListScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    final admin = context.read<AdminService>();
    final l10n = context.l10n;
    final lang = context.contentLang;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminLessonTitle(course.title.forLanguage(lang))),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(l10n.adminNewLesson),
        onPressed: () => pushAdminScreen(
          context,
          LessonFormScreen(course: course),
        ),
      ),
      body: StreamBuilder<List<Lesson>>(
        stream: firestore.watchLessons(course.id),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final lessons = snap.data!;
          if (lessons.isEmpty) {
            return Center(child: Text(l10n.adminNoLessons));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: lessons.length,
            itemBuilder: (context, i) {
              final lesson = lessons[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(lesson.title.forLanguage(lang)),
                  subtitle: Text(
                    l10n.adminLessonMeta(lesson.order, lesson.exerciseCount),
                  ),
                  onTap: () => pushAdminScreen(
                    context,
                    ExerciseListScreen(course: course, lesson: lesson),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => pushAdminScreen(
                          context,
                          LessonFormScreen(course: course, existing: lesson),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(context, admin, course, lesson, lang),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    AdminService admin,
    Course course,
    Lesson lesson,
    AppLanguage lang,
  ) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.adminDeleteLesson),
        content: Text(l10n.adminDeleteLessonBody(lesson.title.forLanguage(lang))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.adminCancel),
          ),
          TextButton(
            onPressed: () async {
              await admin.deleteLesson(course.id, lesson.id);
              await admin.recountLessons(course.id);
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            },
            child: Text(l10n.adminDelete),
          ),
        ],
      ),
    );
  }
}
