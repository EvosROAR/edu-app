import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/track_model.dart';
import '../../services/admin_service.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/streak_service.dart';
import '../../services/locale_service.dart';
import '../admin/admin_dashboard_screen.dart';
import '../admin/admin_gate.dart';
import '../courses/course_list_screen.dart';
import '../../widgets/continue_learning_card.dart';
import '../../widgets/how_it_works_card.dart';
import '../../widgets/stream_error_view.dart';
import '../../widgets/skeleton.dart';

/// Maps a track's `iconName` string (stored in Firestore) to a Flutter
/// icon. Add new entries here whenever a new track is created with a
/// new icon name — keeps icon choice in Firestore data-driven rather
/// than hardcoded per track.
const Map<String, IconData> trackIconMap = {
  'web': Icons.language,
  'mobile': Icons.phone_iphone,
  'code': Icons.code,
  'design': Icons.palette,
  'database': Icons.storage_outlined,
  'backend': Icons.dns_outlined,
};

class TrackSelectorScreen extends StatefulWidget {
  const TrackSelectorScreen({super.key});

  @override
  State<TrackSelectorScreen> createState() => _TrackSelectorScreenState();
}

class _TrackSelectorScreenState extends State<TrackSelectorScreen> {
  int _tracksRetryKey = 0;

  @override
  Widget build(BuildContext context) {
    final firestore = context.read<FirestoreService>();
    final streakService = context.read<StreakService>();
    final admin = context.read<AdminService>();
    final auth = context.read<AuthService>();
    final uid = auth.currentUser!.uid;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pickTrack),
        actions: [
          // Admin entry point — invisible to everyone except accounts with
          // an admins/{uid} doc in Firestore. See AdminService.watchIsAdmin.
          StreamBuilder<bool>(
            stream: admin.watchIsAdmin(uid),
            builder: (context, snap) {
              if (snap.data != true) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.admin_panel_settings_outlined),
                tooltip: l10n.adminManageContentTooltip,
                onPressed: () => pushAdminScreen(context, const AdminDashboardScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const ContinueLearningCard(),
          const HowItWorksCard(),
          StreamBuilder<int>(
            stream: streakService.watchCurrentStreak(uid),
            builder: (context, snap) {
              final streak = snap.data ?? 0;
              if (streak <= 0) return const SizedBox(height: 8);
              final streakL10n = context.l10n;
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.local_fire_department, color: Colors.orange),
                        const SizedBox(width: 12),
                        Text(
                          '$streak ${streakL10n.streakMessage}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          Expanded(
            child: StreamBuilder<List<Track>>(
              key: ValueKey(_tracksRetryKey),
              stream: firestore.watchTracks(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return StreamErrorView(
                    message: context.l10n.loadError,
                    onRetry: () => setState(() => _tracksRetryKey++),
                  );
                }
                if (!snap.hasData) {
                  return const SkeletonTrackList();
                }
                final tracks = snap.data!;
                if (tracks.isEmpty) {
                  return Center(
                    child: Text(context.l10n.noTracks),
                  );
                }
                final lang = context.contentLang;
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tracks.length,
                  itemBuilder: (context, i) {
                    final track = tracks[i];
                    final icon = trackIconMap[track.iconName] ?? Icons.code;
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      margin: const EdgeInsets.only(bottom: 14),
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CourseListScreen(track: track),
                          ),
                        ),
                        child: Semantics(
                          button: true,
                          label: track.title.forLanguage(lang),
                          child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Terminal title bar — dots + a fake file path,
                            // reinforcing the "code editor" identity as a
                            // real window chrome rather than loose dots.
                            Container(
                              width: double.infinity,
                              color: const Color(0xFF14171D),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              child: Row(
                                children: [
                                  _dot(const Color(0xFFEF6F6C)),
                                  const SizedBox(width: 6),
                                  _dot(const Color(0xFFF5A623)),
                                  const SizedBox(width: 6),
                                  _dot(const Color(0xFF5EEAD4)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      '~/tracks/${track.id}.track',
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 12,
                                        color: const Color(0xFF6B7280),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(20),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 28,
                                    backgroundColor:
                                        Theme.of(context).colorScheme.primaryContainer,
                                    child: Icon(icon, size: 28,
                                        color: Theme.of(context).colorScheme.primary),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(track.title.forLanguage(lang),
                                            style: GoogleFonts.jetBrainsMono(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface,
                                            )),
                                        const SizedBox(height: 4),
                                        Text(
                                          track.description.forLanguage(lang),
                                          style: Theme.of(context).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                            ),
                          ],
                        ),
                        ),
                      ),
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

  Widget _dot(Color color) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
