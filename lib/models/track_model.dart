import 'package:cloud_firestore/cloud_firestore.dart';
import 'localized_string.dart';

/// Firestore document shape:
/// ```
/// tracks/{trackId}
///   title: { id: string, en: string }
///   description: { id: string, en: string }
///   iconName: string      // one of the keys in trackIconMap, see track_icons.dart
///   order: number         // display order on the track selector screen
/// ```
///
/// A track is just a named grouping of courses (e.g. "Web Development"
/// groups HTML, CSS, JavaScript, React courses). Courses point back to a
/// track via `Course.trackId`, and are sequenced within that track using
/// the existing `Course.order` field — course order 1 must be completed
/// before order 2 unlocks, etc.
class Track {
  final String id;
  final LocalizedString title;
  final LocalizedString description;
  final String iconName;
  final int order;

  Track({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.order,
  });

  factory Track.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Track(
      id: doc.id,
      title: LocalizedString.fromFirestore(data['title']),
      description: LocalizedString.fromFirestore(data['description']),
      iconName: data['iconName'] ?? 'code',
      order: (data['order'] ?? 0) as int,
    );
  }
}
