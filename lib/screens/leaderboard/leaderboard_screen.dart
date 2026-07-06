import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/leaderboard_entry.dart';
import '../../services/auth_service.dart';
import '../../services/leaderboard_service.dart';
import '../../services/locale_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/stream_error_view.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  LeaderboardSort _sort = LeaderboardSort.currentStreak;
  int _retryKey = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uid = context.read<AuthService>().currentUser!.uid;
    final leaderboard = context.read<LeaderboardService>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.leaderboardTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SegmentedButton<LeaderboardSort>(
              segments: [
                ButtonSegment(
                  value: LeaderboardSort.currentStreak,
                  label: Text(l10n.leaderboardCurrentStreak),
                ),
                ButtonSegment(
                  value: LeaderboardSort.longestStreak,
                  label: Text(l10n.leaderboardBestStreak),
                ),
              ],
              selected: {_sort},
              onSelectionChanged: (s) => setState(() => _sort = s.first),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<LeaderboardEntry>>(
              key: ValueKey('$_sort-$_retryKey'),
              stream: leaderboard.watchTop(sort: _sort),
              builder: (context, snap) {
                if (snap.hasError) {
                  return StreamErrorView(
                    message: l10n.loadError,
                    onRetry: () => setState(() => _retryKey++),
                  );
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final entries = snap.data!;
                if (entries.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.leaderboardEmpty,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final myIndex = entries.indexWhere((e) => e.uid == uid);
                final myRank = myIndex >= 0 ? myIndex + 1 : null;

                return Column(
                  children: [
                    if (myRank != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Text(
                          l10n.leaderboardYourRank(myRank),
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: AppTheme.accent,
                              ),
                        ),
                      ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: entries.length,
                        itemBuilder: (context, i) {
                          final entry = entries[i];
                          final rank = i + 1;
                          final isMe = entry.uid == uid;
                          final value = _sort == LeaderboardSort.currentStreak
                              ? entry.currentStreak
                              : entry.longestStreak;

                          return Card(
                            color: isMe
                                ? Theme.of(context).colorScheme.primaryContainer
                                : null,
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: _RankBadge(rank: rank),
                              title: Text(
                                entry.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.local_fire_department,
                                    size: 18,
                                    color: value > 0 ? Colors.orange : AppTheme.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$value',
                                    style: AppTheme.displayFont(
                                      fontSize: 16,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  final int rank;
  const _RankBadge({required this.rank});

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    switch (rank) {
      case 1:
        bg = const Color(0xFFFFD700);
        fg = Colors.black87;
      case 2:
        bg = const Color(0xFFC0C0C0);
        fg = Colors.black87;
      case 3:
        bg = const Color(0xFFCD7F32);
        fg = Colors.white;
      default:
        bg = AppTheme.surfaceRaised;
        fg = AppTheme.textMuted;
    }

    return CircleAvatar(
      backgroundColor: bg,
      radius: 16,
      child: Text(
        '$rank',
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.bold,
          fontSize: rank <= 3 ? 14 : 12,
        ),
      ),
    );
  }
}
