import 'package:flutter/material.dart';

/// Global key for showing overlays (e.g. onboarding) after auth routes pop.
final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Centralized Firestore collection/field names.
///
/// IMPORTANT: These names must match exactly what your website uses when
/// reading/writing to the same Firebase project. This is what makes
/// "web <-> app sync" work — there is no separate sync mechanism, both
/// clients simply read and write the same documents in Firestore, and
/// Firestore's realtime listeners push updates to whichever client is open.
class FirestoreCollections {
  static const users = 'users';
  static const courses = 'courses';
  static const lessons = 'lessons'; // subcollection of courses/{courseId}
  static const exercises = 'exercises'; // subcollection of lessons/{lessonId}
  static const progress = 'progress'; // top-level, keyed by uid
  static const courseProgress = 'courseProgress'; // subcollection of progress/{uid}
  static const leaderboard = 'leaderboard'; // public streak rankings
}
