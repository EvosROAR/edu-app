import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants.dart';
import '../../models/progress_model.dart';
import '../../services/auth_service.dart';
import '../../services/progress_service.dart';
import '../../services/streak_service.dart';
import '../../services/locale_service.dart';
import '../../theme/app_theme.dart';
import '../../models/achievement.dart';
import '../../widgets/achievements_section.dart';
import '../../widgets/language_settings_card.dart';
import '../onboarding/onboarding_screen.dart';
import '../leaderboard/leaderboard_screen.dart';
import '../../widgets/how_it_works_card.dart';
import '../../widgets/skeleton.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _initials(String? name, String? email) {
    final source = (name?.trim().isNotEmpty == true ? name! : email ?? '?');
    final parts = source.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return source.substring(0, source.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    final streakService = context.read<StreakService>();
    final progressService = context.read<ProgressService>();
    final user = auth.currentUser!;
    final uid = user.uid;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection(FirestoreCollections.users)
            .doc(uid)
            .snapshots(),
        builder: (context, userSnap) {
          if (userSnap.connectionState == ConnectionState.waiting &&
              !userSnap.hasData) {
            return const SkeletonProfile();
          }
          final userData = userSnap.data?.data() ?? {};
          final displayName = user.displayName ??
              userData['displayName'] as String? ??
              'Learner';
          final email = user.email ?? userData['email'] as String? ?? '';
          final longestStreak = (userData['longestStreak'] ?? 0) as int;

          return StreamBuilder<int>(
            stream: streakService.watchCurrentStreak(uid),
            builder: (context, streakSnap) {
              final currentStreak = streakSnap.data ?? 0;

              return StreamBuilder<List<CourseProgressEntry>>(
                stream: progressService.watchActiveCourseProgress(uid),
                builder: (context, progressSnap) {
                  final entries = progressSnap.data ?? const [];
                  final allProgress = entries.map((e) => e.progress).toList();
                  final totalScore =
                      allProgress.fold<int>(0, (acc, p) => acc + p.score);
                  final totalExercises = allProgress.fold<int>(
                    0,
                    (acc, p) => acc + p.completedExerciseIds.length,
                  );
                  final totalLessons = allProgress.fold<int>(
                    0,
                    (acc, p) => acc + p.completedLessonIds.length,
                  );
                  final coursesCompleted = allProgress
                      .where((p) => p.percentComplete >= 100)
                      .length;
                  final achievementCtx = AchievementContext(
                    currentStreak: currentStreak,
                    longestStreak: longestStreak,
                    totalExercises: totalExercises,
                    totalLessons: totalLessons,
                    totalScore: totalScore,
                    coursesCompleted: coursesCompleted,
                  );

                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      _ProfileHeader(
                        initials: _initials(displayName, email),
                        displayName: displayName,
                        email: email,
                      ),
                      const SizedBox(height: 24),
                      _StreakBanner(
                        currentStreak: currentStreak,
                        longestStreak: longestStreak,
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LeaderboardScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.leaderboard_outlined, size: 18),
                        label: Text(l10n.leaderboardTitle),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const LanguageSettingsCard(),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await resetHowItWorksCard();
                          if (context.mounted) await showOnboarding(context);
                        },
                        icon: const Icon(Icons.help_outline, size: 18),
                        label: Text(l10n.howItWorksReplay),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.learningStats,
                        style: AppTheme.displayFont(fontSize: 14, color: AppTheme.textMuted),
                      ),
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.35,
                        children: [
                          _StatCard(
                            icon: Icons.star_rounded,
                            iconColor: AppTheme.warn,
                            label: l10n.totalPoints,
                            value: '$totalScore',
                          ),
                          _StatCard(
                            icon: Icons.check_circle_outline,
                            iconColor: AppTheme.accent,
                            label: l10n.exercisesDone,
                            value: '$totalExercises',
                          ),
                          _StatCard(
                            icon: Icons.menu_book_outlined,
                            iconColor: const Color(0xFF818CF8),
                            label: l10n.lessonsDone,
                            value: '$totalLessons',
                          ),
                          _StatCard(
                            icon: Icons.school_outlined,
                            iconColor: const Color(0xFF34D399),
                            label: l10n.activeCourses,
                            value: '${allProgress.where((p) => p.score > 0 || p.completedExerciseIds.isNotEmpty).length}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      AchievementsSection(stats: achievementCtx),
                      if (entries.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        _CourseProgressSection(entries: entries),
                      ],
                      const SizedBox(height: 32),
                      OutlinedButton.icon(
                        onPressed: () => auth.signOut(),
                        icon: const Icon(Icons.logout, size: 18),
                        label: Text(l10n.signOut),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.danger,
                          side: BorderSide(color: AppTheme.danger.withValues(alpha: 0.5)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String initials;
  final String displayName;
  final String email;

  const _ProfileHeader({
    required this.initials,
    required this.displayName,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.surfaceRaised,
            AppTheme.surfaceRaised,
            AppTheme.accent.withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: const Color(0xFF262B36)),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppTheme.accent.withValues(alpha: 0.3), AppTheme.accentDim.withValues(alpha: 0.1)],
              ),
              border: Border.all(color: AppTheme.accent.withValues(alpha: 0.4), width: 2),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: AppTheme.displayFont(
                fontSize: 28,
                weight: FontWeight.w700,
                color: AppTheme.accent,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            displayName,
            style: AppTheme.displayFont(
              fontSize: 20,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}

class _StreakBanner extends StatelessWidget {
  final int currentStreak;
  final int longestStreak;

  const _StreakBanner({required this.currentStreak, required this.longestStreak});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: const Color(0xFF262B36)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.warn.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.local_fire_department, color: AppTheme.warn, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentStreak > 0
                      ? '$currentStreak ${l10n.streakMessage}'
                      : l10n.startStreakToday,
                  style: AppTheme.displayFont(fontSize: 16, weight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  '${l10n.bestRecord}: ${l10n.days(longestStreak)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: const Color(0xFF262B36)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: iconColor, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppTheme.displayFont(fontSize: 22, weight: FontWeight.w700),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CourseProgressSection extends StatefulWidget {
  final List<CourseProgressEntry> entries;

  const _CourseProgressSection({required this.entries});

  @override
  State<_CourseProgressSection> createState() => _CourseProgressSectionState();
}

class _CourseProgressSectionState extends State<_CourseProgressSection> {
  static const _collapsedCount = 3;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sorted = [...widget.entries]
      ..sort((a, b) => b.progress.percentComplete.compareTo(a.progress.percentComplete));
    final canCollapse = sorted.length > _collapsedCount;
    final visible = !_expanded && canCollapse
        ? sorted.take(_collapsedCount).toList()
        : sorted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.progressPerCourse,
          style: AppTheme.displayFont(fontSize: 14, color: AppTheme.textMuted),
        ),
        const SizedBox(height: 12),
        ...visible.map((e) => _CourseProgressTile(entry: e)),
        if (canCollapse)
          TextButton(
            onPressed: () => setState(() => _expanded = !_expanded),
            child: Text(_expanded ? l10n.showLessProgress : l10n.showAllProgress),
          ),
      ],
    );
  }
}

class _CourseProgressTile extends StatelessWidget {
  final CourseProgressEntry entry;

  const _CourseProgressTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final progress = entry.progress;
    final l10n = context.l10n;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.courseTitle.forLanguage(context.contentLang),
                    style: AppTheme.displayFont(fontSize: 13, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.pointsAndExercises(
                      progress.score,
                      progress.completedExerciseIds.length,
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Text(
              '${progress.percentComplete.toStringAsFixed(0)}%',
              style: AppTheme.displayFont(
                fontSize: 16,
                weight: FontWeight.w700,
                color: AppTheme.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
