import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../services/locale_service.dart';

/// Compact ID / EN toggle for login, signup, and forgot-password screens.
class AuthLanguageToggle extends StatelessWidget {
  const AuthLanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final localeService = context.watch<LocaleService>();
    final l10n = localeService.l10n;

    return SegmentedButton<AppLanguage>(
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
      onSelectionChanged: (selection) => localeService.setLanguage(selection.first),
      style: const ButtonStyle(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
