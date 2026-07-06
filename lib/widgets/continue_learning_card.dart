import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/progress_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/progress_service.dart';
import '../services/locale_service.dart';
import '../theme/app_theme.dart';
import '../screens/courses/lesson_viewer_screen.dart';

/// Home-screen card that jumps the learner back to their most recent lesson.
class ContinueLearningCard extends StatelessWidget {
  const ContinueLearningCard({super.key});

  Future<void> _openLesson(BuildContext context, ContinueLearningInfo info) async {
    final firestore = context.read<FirestoreService>();
    final course = await firestore.getCourse(info.courseId);
    final lesson = await firestore.getLesson(info.courseId, info.lessonId);
    if (!context.mounted || lesson == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LessonViewerScreen(
          course: course,
          lesson: lesson,
          totalLessonsInCourse: info.totalLessonsInCourse,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthService>().currentUser!.uid;
    final progressService = context.read<ProgressService>();

    return StreamBuilder<ContinueLearningInfo?>(
      stream: progressService.watchContinueLearning(uid),
      builder: (context, snap) {
        final info = snap.data;
        if (info == null) return const SizedBox.shrink();
        final l10n = context.l10n;
        final lang = context.contentLang;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.accent.withValues(alpha: 0.12),
                  AppTheme.surface,
                ],
              ),
              border: Border.all(color: AppTheme.accent.withValues(alpha: 0.25)),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                onTap: () => _openLesson(context, info),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.accent.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.play_circle_filled,
                                color: AppTheme.accent, size: 26),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.continueLearning,
                                  style: GoogleFonts.jetBrainsMono(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.accent,
                                  ),
                                ),
                                Text(
                                  info.courseTitle.forLanguage(lang),
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppTheme.textMuted,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.arrow_forward_rounded,
                              color: AppTheme.accent.withValues(alpha: 0.7)),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        info.lessonTitle.forLanguage(lang),
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (info.percentComplete / 100).clamp(0.0, 1.0),
                          minHeight: 5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.courseProgressPercent(info.percentComplete.round()),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textMuted,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
