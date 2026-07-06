import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../services/locale_service.dart';
import '../theme/app_theme.dart';

class LanguageSettingsCard extends StatelessWidget {
  const LanguageSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final localeService = context.watch<LocaleService>();
    final l10n = localeService.l10n;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: const Color(0xFF262B36)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.language, color: AppTheme.accent.withValues(alpha: 0.9), size: 22),
              const SizedBox(width: 10),
              Text(
                l10n.settings,
                style: AppTheme.displayFont(fontSize: 14, color: AppTheme.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(l10n.languageLabel, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 10),
          SegmentedButton<AppLanguage>(
            segments: [
              ButtonSegment(
                value: AppLanguage.id,
                label: Text(l10n.languageIndonesian),
              ),
              ButtonSegment(
                value: AppLanguage.en,
                label: Text(l10n.languageEnglish),
              ),
            ],
            selected: {localeService.language},
            onSelectionChanged: (s) => localeService.setLanguage(s.first),
          ),
        ],
      ),
    );
  }
}
