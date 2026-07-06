import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/locale_service.dart';
import '../theme/app_theme.dart';

const _howItWorksDismissedKey = 'how_it_works_dismissed';

/// Compact tips on the home screen — dismissible, bilingual.
class HowItWorksCard extends StatefulWidget {
  const HowItWorksCard({super.key});

  @override
  State<HowItWorksCard> createState() => _HowItWorksCardState();
}

class _HowItWorksCardState extends State<HowItWorksCard> {
  bool _visible = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _visible = !(prefs.getBool(_howItWorksDismissedKey) ?? false);
        _loaded = true;
      });
    }
  }

  Future<void> _dismiss() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_howItWorksDismissedKey, true);
    if (mounted) setState(() => _visible = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || !_visible) return const SizedBox.shrink();

    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        color: AppTheme.surfaceRaised,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.lightbulb_outline,
                      size: 18, color: AppTheme.accent.withValues(alpha: 0.9)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.howItWorksTitle,
                      style: AppTheme.displayFont(fontSize: 13, color: AppTheme.accent),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: _dismiss,
                    tooltip: l10n.dismiss,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _tip(Icons.play_circle_outline, l10n.howItWorksTip1),
              const SizedBox(height: 6),
              _tip(Icons.lock_outline, l10n.howItWorksTip2),
              const SizedBox(height: 6),
              _tip(Icons.local_fire_department_outlined, l10n.howItWorksTip3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tip(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppTheme.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textMuted,
                  height: 1.35,
                ),
          ),
        ),
      ],
    );
  }
}

/// Clears dismissal so the tips card shows again (e.g. after replaying onboarding).
Future<void> resetHowItWorksCard() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_howItWorksDismissedKey, false);
}
