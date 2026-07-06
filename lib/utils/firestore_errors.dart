import 'package:cloud_firestore/cloud_firestore.dart';

/// True when a Firestore write failed because the device is offline.
bool isOfflineFirestoreError(Object error) {
  if (error is FirebaseException) {
    return error.code == 'unavailable' || error.code == 'failed-precondition';
  }
  final message = error.toString().toLowerCase();
  return message.contains('unavailable') ||
      message.contains('offline') ||
      message.contains('network');
}
