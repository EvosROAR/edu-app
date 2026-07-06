import '../l10n/app_localizations.dart';

/// Bilingual user-facing text stored in Firestore as `{ id: "...", en: "..." }`.
/// Plain strings from older documents are treated as Indonesian (`id`).
class LocalizedString {
  final String id;
  final String en;

  const LocalizedString({this.id = '', this.en = ''});

  /// Returns [en] when the learner chose English and a translation exists;
  /// otherwise falls back to [id].
  String forLanguage(AppLanguage lang) {
    if (lang == AppLanguage.en && en.trim().isNotEmpty) return en;
    return id;
  }

  bool get isEmpty => id.isEmpty && en.isEmpty;
  bool get isNotEmpty => !isEmpty;

  /// Primary authoring language — used in admin lists.
  String get primary => id.isNotEmpty ? id : en;

  bool matchesQuery(String query) {
    if (query.isEmpty) return true;
    final q = query.toLowerCase();
    return id.toLowerCase().contains(q) || en.toLowerCase().contains(q);
  }

  factory LocalizedString.fromFirestore(dynamic value) {
    if (value is Map) {
      return LocalizedString(
        id: (value['id'] ?? '').toString(),
        en: (value['en'] ?? '').toString(),
      );
    }
    final s = (value ?? '').toString();
    return LocalizedString(id: s, en: '');
  }

  Map<String, String> toMap() => {'id': id, 'en': en};

  static const empty = LocalizedString();
}

/// Bilingual list fields (e.g. multiple-choice options).
class LocalizedStringList {
  final List<String> id;
  final List<String> en;

  const LocalizedStringList({this.id = const [], this.en = const []});

  List<String> forLanguage(AppLanguage lang) {
    if (lang == AppLanguage.en && en.isNotEmpty) return en;
    return id;
  }

  bool get isEmpty => id.isEmpty && en.isEmpty;

  factory LocalizedStringList.fromFirestore(dynamic value) {
    if (value is Map) {
      return LocalizedStringList(
        id: List<String>.from(value['id'] ?? const []),
        en: List<String>.from(value['en'] ?? const []),
      );
    }
    if (value is List) {
      return LocalizedStringList(id: List<String>.from(value), en: const []);
    }
    return const LocalizedStringList();
  }

  Map<String, dynamic> toMap() => {'id': id, 'en': en};
}
