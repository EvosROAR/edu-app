import 'package:flutter/material.dart';

/// Client-side achievements — unlocked from existing Firestore stats, no extra
/// backend needed. Display strings live in [AppLocalizations.achievementTitle].
class Achievement {
  final String id;
  final IconData icon;
  final Color color;
  final int target;

  const Achievement({
    required this.id,
    required this.icon,
    required this.color,
    required this.target,
  });
}

class AchievementContext {
  final int currentStreak;
  final int longestStreak;
  final int totalExercises;
  final int totalLessons;
  final int totalScore;
  final int coursesCompleted;

  const AchievementContext({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalExercises,
    required this.totalLessons,
    required this.totalScore,
    required this.coursesCompleted,
  });

  /// Best streak ever — used so streak badges stay unlocked after a break.
  int get bestStreak =>
      currentStreak > longestStreak ? currentStreak : longestStreak;
}

const allAchievements = <Achievement>[
  Achievement(
    id: 'first_step',
    icon: Icons.play_arrow_rounded,
    color: Color(0xFF5EEAD4),
    target: 1,
  ),
  Achievement(
    id: 'on_fire',
    icon: Icons.local_fire_department,
    color: Color(0xFFF5A623),
    target: 3,
  ),
  Achievement(
    id: 'dedicated',
    icon: Icons.whatshot_rounded,
    color: Color(0xFFFB923C),
    target: 7,
  ),
  Achievement(
    id: 'reader',
    icon: Icons.menu_book_rounded,
    color: Color(0xFF818CF8),
    target: 5,
  ),
  Achievement(
    id: 'scholar',
    icon: Icons.school_rounded,
    color: Color(0xFF34D399),
    target: 15,
  ),
  Achievement(
    id: 'scorer',
    icon: Icons.star_rounded,
    color: Color(0xFFFBBF24),
    target: 50,
  ),
  Achievement(
    id: 'master',
    icon: Icons.emoji_events_rounded,
    color: Color(0xFFA78BFA),
    target: 200,
  ),
  Achievement(
    id: 'graduate',
    icon: Icons.workspace_premium_rounded,
    color: Color(0xFF5EEAD4),
    target: 1,
  ),
];

int achievementCurrent(Achievement a, AchievementContext ctx) {
  switch (a.id) {
    case 'first_step':
      return ctx.totalExercises;
    case 'on_fire':
    case 'dedicated':
      return ctx.bestStreak;
    case 'reader':
    case 'scholar':
      return ctx.totalLessons;
    case 'scorer':
    case 'master':
      return ctx.totalScore;
    case 'graduate':
      return ctx.coursesCompleted;
    default:
      return 0;
  }
}

bool achievementIsUnlocked(Achievement a, AchievementContext ctx) =>
    achievementCurrent(a, ctx) >= a.target;

double achievementProgressRatio(Achievement a, AchievementContext ctx) =>
    (achievementCurrent(a, ctx) / a.target).clamp(0.0, 1.0);

List<Achievement> unlockedAchievements(AchievementContext ctx) =>
    allAchievements.where((a) => achievementIsUnlocked(a, ctx)).toList();
