import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';

/// Persists and broadcasts the active app language (ID / EN).
class LocaleService extends ChangeNotifier {
  static const _prefKey = 'app_language';

  AppLanguage _language = AppLanguage.id;

  AppLanguage get language => _language;
  Locale get locale => _language.locale;
  AppLocalizations get l10n => AppLocalizations(_language);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _language = AppLanguageX.fromCode(prefs.getString(_prefKey));
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage lang) async {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, lang.code);
  }
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n => watch<LocaleService>().l10n;

  /// Active learner language — use when resolving Firestore content fields.
  AppLanguage get contentLang => watch<LocaleService>().language;
}
