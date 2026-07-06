import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course_model.dart';
import '../../models/progress_model.dart';
import '../../models/track_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/progress_service.dart';
import '../../services/locale_service.dart';
import '../../utils/course_unlock.dart';
import '../../widgets/course_card.dart';
import '../../widgets/stream_error_view.dart';
import '../../widgets/skeleton.dart';
import 'course_detail_screen.dart';

/// Shows courses belonging to a single [track], in sequence order, with a
/// A course is locked until every lower-[order] course in the track reaches
/// 100%. Courses already completed stay unlocked if new courses are added above.
class CourseListScreen extends StatefulWidget {
  final Track track;
  const CourseListScreen({super.key, required this.track});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  String _query = '';
  int _coursesRetryKey = 0;

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    final progressService = context.read<ProgressService>();
    final uid = context.read<AuthService>().currentUser!.uid;
    final l10n = context.l10n;
    final lang = context.contentLang;

    return Scaffold(
      appBar: AppBar(title: Text(widget.track.title.forLanguage(lang))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: l10n.searchCourses,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Course>>(
              key: ValueKey(_coursesRetryKey),
              stream: firestore.watchCoursesForTrack(widget.track.id),
              builder: (context, courseSnap) {
                if (courseSnap.hasError) {
                  return StreamErrorView(
                    message: l10n.loadError,
                    onRetry: () => setState(() => _coursesRetryKey++),
                  );
                }
                if (!courseSnap.hasData) {
                  return const SkeletonCourseList();
                }
                final allCourses = courseSnap.data!;
                if (allCourses.isEmpty) {
                  return Center(child: Text(l10n.noCoursesInTrack));
                }

                // Filter for display, but keep the FULL unfiltered list
                // around for lock-sequence calculation — searching must
                // never change which course counts as "previous".
                final visibleCourses = _query.isEmpty
                    ? allCourses
                    : allCourses
                        .where((c) => c.title.matchesQuery(_query))
                        .toList();

                if (visibleCourses.isEmpty) {
                  return Center(child: Text(l10n.noCourseMatch));
                }

                return StreamBuilder<List<CourseProgress>>(
                  stream: progressService.watchAllCourseProgress(uid),
                  builder: (context, allProgressSnap) {
                    final percentById =
                        progressPercentMap(allProgressSnap.data ?? const []);

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: visibleCourses.length,
                      itemBuilder: (context, i) {
                        final course = visibleCourses[i];
                        final percent = percentById[course.id] ?? 0;
                        final locked = isCourseLocked(
                          course: course,
                          trackCourses: allCourses,
                          percentComplete: percent,
                          percentByCourseId: percentById,
                        );
                        return _buildTile(context, course, percent, locked: locked);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTile(
    BuildContext context,
    Course course,
    double percent, {
    required bool locked,
  }) {
    return Opacity(
      opacity: locked ? 0.5 : 1,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Stack(
          children: [
            CourseCard(
              course: course,
              percentComplete: percent == 0 ? null : percent,
              onTap: locked
                  ? () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(context.l10n.courseLocked)),
                      )
                  : () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CourseDetailScreen(course: course),
                        ),
                      ),
            ),
            if (locked)
              const Positioned(
                top: 10,
                right: 10,
                child: Icon(Icons.lock, color: Colors.white70),
              ),
          ],
        ),
      ),
    );
  }
}
