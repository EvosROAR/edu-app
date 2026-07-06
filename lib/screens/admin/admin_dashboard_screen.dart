import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course_model.dart';
import '../../models/track_model.dart';
import '../../l10n/app_localizations.dart';
import '../../services/admin_service.dart';
import '../../services/firestore_service.dart';
import '../../services/locale_service.dart';
import '../../widgets/tech_badge.dart';
import 'course_form_screen.dart';
import 'lesson_list_screen.dart';
import 'track_form_dialog.dart';
import 'admin_gate.dart';

/// Entry point for content management. Only reachable if
/// AdminService.watchIsAdmin returns true for the current user — see the
/// admin icon button gated in track_selector_screen.dart.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    final admin = context.read<AdminService>();
    final l10n = context.l10n;
    final lang = context.contentLang;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminTitle)),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(l10n.adminNewTrack),
        onPressed: () => showTrackFormDialog(context, admin),
      ),
      body: StreamBuilder<List<Course>>(
        stream: firestore.watchAllCourses(),
        builder: (context, allCoursesSnap) {
          if (allCoursesSnap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.adminLoadCoursesFailed(allCoursesSnap.error!)),
              ),
            );
          }
          final allCourses = allCoursesSnap.data ?? [];

          return StreamBuilder<List<Track>>(
            stream: firestore.watchTracks(),
            builder: (context, trackSnap) {
              if (trackSnap.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(l10n.adminLoadTracksFailed(trackSnap.error!)),
                  ),
                );
              }
              if (!trackSnap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final tracks = trackSnap.data!;
              if (tracks.isEmpty) {
                return Center(child: Text(l10n.adminNoTracks));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: tracks.length,
                itemBuilder: (context, i) {
                  final track = tracks[i];
                  final courses =
                      allCourses.where((c) => c.trackId == track.id).toList();
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  track.title.forLanguage(lang),
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                tooltip: l10n.adminDeleteTrackTooltip,
                                onPressed: () =>
                                    _confirmDeleteTrack(context, admin, track, lang),
                              ),
                            ],
                          ),
                          const Divider(),
                          if (courses.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                l10n.adminNoCoursesInTrack,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            )
                          else
                            ...courses.map((course) => ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: course.language.isNotEmpty
                                      ? TechBadge(
                                          language: course.language, size: 28)
                                      : const Icon(Icons.circle_outlined),
                                  title: Text(course.title.forLanguage(lang)),
                                  subtitle: Text(
                                    l10n.adminCourseOrderStatus(
                                      course.order,
                                      course.published,
                                    ),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.menu_book, size: 20),
                                        tooltip: l10n.adminManageLessonsTooltip,
                                        onPressed: () => pushAdminScreen(
                                          context,
                                          LessonListScreen(course: course),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined, size: 20),
                                        tooltip: l10n.adminEditCourseTooltip,
                                        onPressed: () => pushAdminScreen(
                                          context,
                                          CourseFormScreen(
                                            track: track,
                                            existing: course,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, size: 20),
                                        tooltip: l10n.adminDeleteCourseTooltip,
                                        onPressed: () => _confirmDeleteCourse(
                                          context,
                                          admin,
                                          course,
                                          lang,
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              icon: const Icon(Icons.add),
                              label: Text(l10n.adminNewCourse),
                              onPressed: () => pushAdminScreen(
                                context,
                                CourseFormScreen(track: track),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  void _confirmDeleteTrack(
    BuildContext context,
    AdminService admin,
    Track track,
    AppLanguage lang,
  ) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.adminDeleteTrack),
        content: Text(l10n.adminDeleteTrackBody(track.title.forLanguage(lang))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.adminCancel),
          ),
          TextButton(
            onPressed: () {
              admin.deleteTrack(track.id);
              Navigator.of(dialogContext).pop();
            },
            child: Text(l10n.adminDelete),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteCourse(
    BuildContext context,
    AdminService admin,
    Course course,
    AppLanguage lang,
  ) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.adminDeleteCourse),
        content: Text(l10n.adminDeleteCourseBody(course.title.forLanguage(lang))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.adminCancel),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await admin.deleteCourse(course.id);
            },
            child: Text(l10n.adminDelete),
          ),
        ],
      ),
    );
  }
}
