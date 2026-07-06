import 'package:cloud_firestore/cloud_firestore.dart';
import 'localized_string.dart';

/// Firestore document shape:
/// ```
/// courses/{courseId}/lessons/{lessonId}
///   title: { id: string, en: string }
///   contentMarkdown: { id: string, en: string }
///   videoUrl: string?         // optional, stored in Firebase Storage or
///                             // an external CDN URL
///   order: number
///   exerciseCount: number     // denormalized
/// ```
class Lesson {
  final String id;
  final String courseId;
  final LocalizedString title;
  final LocalizedString contentMarkdown;
  final String? videoUrl;
  final int order;
  final int exerciseCount;

  Lesson({
    required this.id,
    required this.courseId,
    required this.title,
    required this.contentMarkdown,
    this.videoUrl,
    required this.order,
    required this.exerciseCount,
  });

  factory Lesson.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String courseId,
  ) {
    final data = doc.data() ?? {};
    return Lesson(
      id: doc.id,
      courseId: courseId,
      title: LocalizedString.fromFirestore(data['title']),
      contentMarkdown: LocalizedString.fromFirestore(data['contentMarkdown']),
      videoUrl: data['videoUrl'],
      order: (data['order'] ?? 0) as int,
      exerciseCount: (data['exerciseCount'] ?? 0) as int,
    );
  }
}
