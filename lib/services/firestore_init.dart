import 'package:cloud_firestore/cloud_firestore.dart';

/// Enables on-device Firestore cache so recently viewed content works offline.
Future<void> configureFirestore() async {
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );
}
