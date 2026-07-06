import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../theme/app_theme.dart';
import '../../services/locale_service.dart';
import '../../l10n/app_localizations.dart';

/// Full-screen celebration shown when a learner finishes all exercises in a lesson.
class ExerciseCompleteScreen extends StatefulWidget {
  final int sessionScore;
  final int correctCount;
  final int totalCount;
  final String lessonTitle;
  final String courseTitle;

  const ExerciseCompleteScreen({
    super.key,
    required this.sessionScore,
    required this.correctCount,
    required this.totalCount,
    required this.lessonTitle,
    required this.courseTitle,
  });

  @override
  State<ExerciseCompleteScreen> createState() => _ExerciseCompleteScreenState();
}

class _ExerciseCompleteScreenState extends State<ExerciseCompleteScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  double get _accuracy =>
      widget.totalCount == 0 ? 0 : widget.correctCount / widget.totalCount;

  String _message(AppLocalizations l10n) => l10n.completeMessage(_accuracy);

  Color get _accentColor {
    if (_accuracy >= 0.8) return AppTheme.accent;
    if (_accuracy >= 0.5) return AppTheme.warn;
    return AppTheme.danger;
  }

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _scale = CurvedAnimation(parent: _anim, curve: Curves.elasticOut);
    _fade = CurvedAnimation(parent: _anim, curve: const Interval(0.3, 1.0, curve: Curves.easeOut));
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.bg,
              AppTheme.bg,
              _accentColor.withValues(alpha: 0.06),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const Spacer(flex: 2),
                ScaleTransition(
                  scale: _scale,
                  child: CircularPercentIndicator(
                    radius: 90,
                    lineWidth: 10,
                    percent: _accuracy.clamp(0.0, 1.0),
                    circularStrokeCap: CircularStrokeCap.round,
                    progressColor: _accentColor,
                    backgroundColor: const Color(0xFF262B36),
                    center: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _accuracy >= 0.8 ? Icons.emoji_events_rounded : Icons.check_circle_rounded,
                          size: 40,
                          color: _accentColor,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${(_accuracy * 100).round()}%',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                FadeTransition(
                  opacity: _fade,
                  child: Column(
                    children: [
                      Text(
                        l10n.exerciseComplete,
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _message(l10n),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: _accentColor,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.lessonTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textMuted,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
                FadeTransition(
                  opacity: _fade,
                  child: Row(
                    children: [
                      Expanded(child: _ResultChip(
                        icon: Icons.star_rounded,
                        label: l10n.points,
                        value: '${widget.sessionScore}',
                        color: AppTheme.warn,
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: _ResultChip(
                        icon: Icons.check_rounded,
                        label: l10n.correctLabel,
                        value: '${widget.correctCount}/${widget.totalCount}',
                        color: AppTheme.accent,
                      )),
                    ],
                  ),
                ),
                const Spacer(flex: 3),
                FadeTransition(
                  opacity: _fade,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF262B36)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.cloud_done_outlined,
                                size: 20, color: AppTheme.accent.withValues(alpha: 0.8)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.progressSaved,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.textMuted,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.backToLesson),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.courseTitle,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textMuted,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _ResultChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: const Color(0xFF262B36)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}
