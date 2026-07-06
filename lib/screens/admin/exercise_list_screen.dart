import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../models/course_model.dart';
import '../../models/exercise_model.dart';
import '../../models/lesson_model.dart';
import '../../services/admin_service.dart';
import '../../services/firestore_service.dart';
import '../../services/locale_service.dart';
import 'admin_gate.dart';
import 'exercise_form_screen.dart';

class ExerciseListScreen extends StatelessWidget {
  final Course course;
  final Lesson lesson;
  const ExerciseListScreen({super.key, required this.course, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    final admin = context.read<AdminService>();
    final l10n = context.l10n;
    final lang = context.contentLang;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminExerciseTitle(lesson.title.forLanguage(lang))),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(l10n.adminNewExercise),
        onPressed: () => pushAdminScreen(
          context,
          ExerciseFormScreen(course: course, lesson: lesson),
        ),
      ),
      body: StreamBuilder<List<Exercise>>(
        stream: firestore.watchExercises(course.id, lesson.id),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final exercises = snap.data!;
          if (exercises.isEmpty) {
            return Center(child: Text(l10n.adminNoExercises));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: exercises.length,
            itemBuilder: (context, i) {
              final ex = exercises[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(child: Text('${ex.order}')),
                  title: Text(
                    ex.question.forLanguage(lang),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(l10n.adminExerciseMeta(ex.type.name, ex.points)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => pushAdminScreen(
                          context,
                          ExerciseFormScreen(
                            course: course,
                            lesson: lesson,
                            existing: ex,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(context, admin, ex, lang),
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

  void _confirmDelete(BuildContext context, AdminService admin, Exercise ex, AppLanguage lang) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.adminDeleteExercise),
        content: Text(
          ex.question.forLanguage(lang),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.adminCancel),
          ),
          TextButton(
            onPressed: () async {
              await admin.deleteExercise(course.id, lesson.id, ex.id);
              await admin.recountExercises(course.id, lesson.id);
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            },
            child: Text(l10n.adminDelete),
          ),
        ],
      ),
    );
  }
}
