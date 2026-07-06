/// Shared streak date keys and display logic for [StreakService] / [LeaderboardService].
class StreakUtils {
  StreakUtils._();

  static String todayKey([DateTime? now]) {
    final d = now ?? DateTime.now();
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  static String yesterdayKey([DateTime? now]) {
    final d = (now ?? DateTime.now()).subtract(const Duration(days: 1));
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  /// Streak shown in UI — 0 if the learner missed yesterday and today.
  static int effectiveCurrentStreak(Map<String, dynamic> data, [DateTime? now]) {
    final lastActiveDate = data['lastActiveDate'] as String?;
    final streak = (data['currentStreak'] ?? 0) as int;
    final today = todayKey(now);
    final yesterday = yesterdayKey(now);
    if (lastActiveDate != today && lastActiveDate != yesterday) return 0;
    return streak;
  }
}
