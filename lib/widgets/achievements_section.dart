import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../l10n/app_localizations.dart';
import '../models/achievement.dart';
import '../services/locale_service.dart';
import '../theme/app_theme.dart';

class AchievementsSection extends StatelessWidget {
  final AchievementContext stats;

  const AchievementsSection({super.key, required this.stats});

  void _showAllAchievements(BuildContext context) {
    final l10n = context.read<LocaleService>().l10n;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final unlockedCount = unlockedAchievements(stats).length;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFF262B36),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      Text(
                        l10n.allAchievements,
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '$unlockedCount/${allAchievements.length}',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 13,
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    itemCount: allAchievements.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final a = allAchievements[i];
                      final unlocked = achievementIsUnlocked(a, stats);
                      return _AchievementListTile(
                        achievement: a,
                        stats: stats,
                        unlocked: unlocked,
                        l10n: l10n,
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final unlocked = unlockedAchievements(stats);
    final lockedCount = allAchievements.length - unlocked.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _showAllAchievements(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Text(
                  l10n.achievements,
                  style: AppTheme.displayFont(fontSize: 14, color: AppTheme.textMuted),
                ),
                const Spacer(),
                Text(
                  '${unlocked.length}/${allAchievements.length}',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 12,
                    color: AppTheme.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, size: 18, color: AppTheme.textMuted),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: unlocked.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              if (i < unlocked.length) {
                return _UnlockedBadge(achievement: unlocked[i]);
              }
              return _SeeAllBadge(
                lockedCount: lockedCount,
                onTap: () => _showAllAchievements(context),
              );
            },
          ),
        ),
        if (unlocked.isEmpty) ...[
          const SizedBox(height: 8),
          Text(
            l10n.noBadgesYet,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textMuted,
                ),
          ),
        ],
      ],
    );
  }
}

class _UnlockedBadge extends StatelessWidget {
  final Achievement achievement;

  const _UnlockedBadge({required this.achievement});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: 80,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: achievement.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: achievement.color.withValues(alpha: 0.45)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(achievement.icon, color: achievement.color, size: 28),
          const SizedBox(height: 6),
          Text(
            l10n.achievementTitle(achievement.id),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _SeeAllBadge extends StatelessWidget {
  final int lockedCount;
  final VoidCallback onTap;

  const _SeeAllBadge({required this.lockedCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 80,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.accent.withValues(alpha: 0.35),
              width: 1.5,
              strokeAlign: BorderSide.strokeAlignInside,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_rounded, color: AppTheme.accent.withValues(alpha: 0.8), size: 28),
              const SizedBox(height: 4),
              Text(
                lockedCount > 0 ? '+$lockedCount' : l10n.all,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.accent,
                ),
              ),
              Text(
                l10n.seeAll,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 8,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AchievementListTile extends StatelessWidget {
  final Achievement achievement;
  final AchievementContext stats;
  final bool unlocked;
  final AppLocalizations l10n;

  const _AchievementListTile({
    required this.achievement,
    required this.stats,
    required this.unlocked,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = achievementProgressRatio(achievement, stats);
    final current = achievementCurrent(achievement, stats);
    final label = l10n.achievementProgressLabel(current, achievement.target, unlocked);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unlocked
            ? achievement.color.withValues(alpha: 0.08)
            : AppTheme.surfaceRaised,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: unlocked
              ? achievement.color.withValues(alpha: 0.35)
              : const Color(0xFF262B36),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: unlocked
                  ? achievement.color.withValues(alpha: 0.15)
                  : const Color(0xFF262B36),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              unlocked ? achievement.icon : Icons.lock_outline,
              color: unlocked ? achievement.color : AppTheme.textMuted,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.achievementTitle(achievement.id),
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: unlocked ? AppTheme.textPrimary : AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.achievementDescription(achievement.id),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textMuted,
                      ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: unlocked ? 1.0 : ratio,
                    minHeight: 4,
                    backgroundColor: const Color(0xFF262B36),
                    color: achievement.color,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: unlocked ? achievement.color : AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
