import 'package:edu_app/utils/streak_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final monday = DateTime(2026, 7, 6);

  group('StreakUtils.todayKey', () {
    test('formats as yyyy-MM-dd', () {
      expect(StreakUtils.todayKey(monday), '2026-07-06');
    });
  });

  group('StreakUtils.yesterdayKey', () {
    test('is one day before todayKey', () {
      expect(StreakUtils.yesterdayKey(monday), '2026-07-05');
    });
  });

  group('StreakUtils.effectiveCurrentStreak', () {
    test('returns 0 when last active was two days ago', () {
      expect(
        StreakUtils.effectiveCurrentStreak(
          {'currentStreak': 5, 'lastActiveDate': '2026-07-04'},
          monday,
        ),
        0,
      );
    });

    test('returns stored streak when active today', () {
      expect(
        StreakUtils.effectiveCurrentStreak(
          {'currentStreak': 5, 'lastActiveDate': '2026-07-06'},
          monday,
        ),
        5,
      );
    });

    test('returns stored streak when active yesterday', () {
      expect(
        StreakUtils.effectiveCurrentStreak(
          {'currentStreak': 5, 'lastActiveDate': '2026-07-05'},
          monday,
        ),
        5,
      );
    });
  });
}
