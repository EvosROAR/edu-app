import 'package:cloud_firestore/cloud_firestore.dart';
import 'localized_string.dart';

/// Represents a single document in the top-level `courses` collection.
///
/// Firestore document shape (matches what the website should write):
/// ```
/// courses/{courseId}
///   title: { id: string, en: string }
///   description: { id: string, en: string }
///   thumbnailUrl: string
///   tags: string[]
///   trackId: string          // which learning track this belongs to, see track_model.dart
///   language: string         // key into techBadgeMap, see widgets/tech_badge.dart (e.g. 'html', 'javascript')
///   order: number            // sort order WITHIN the track — also drives sequential unlock
///   lessonCount: number      // denormalized for quick display, keep in sync
///   published: bool
///   createdAt: timestamp
///   updatedAt: timestamp
/// ```
///
/// Older documents may still store `title` / `description` as plain strings;
/// those are read as Indonesian with an empty English translation.
class Course {
  final String id;
  final LocalizedString title;
  final LocalizedString description;
  final String thumbnailUrl;
  final List<String> tags;
  final String trackId;
  final String language;
  final int order;
  final int lessonCount;
  final bool published;

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.tags,
    required this.trackId,
    required this.language,
    required this.order,
    required this.lessonCount,
    required this.published,
  });

  factory Course.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Course(
      id: doc.id,
      title: LocalizedString.fromFirestore(data['title']),
      description: LocalizedString.fromFirestore(data['description']),
      thumbnailUrl: data['thumbnailUrl'] ?? '',
      tags: List<String>.from(data['tags'] ?? const []),
      trackId: data['trackId'] ?? '',
      language: data['language'] ?? '',
      order: (data['order'] ?? 0) as int,
      lessonCount: (data['lessonCount'] ?? 0) as int,
      published: data['published'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title.toMap(),
      'description': description.toMap(),
      'thumbnailUrl': thumbnailUrl,
      'tags': tags,
      'trackId': trackId,
      'language': language,
      'order': order,
      'lessonCount': lessonCount,
      'published': published,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
