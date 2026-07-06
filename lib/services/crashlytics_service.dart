import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Wires Flutter / Dart errors into Firebase Crashlytics (mobile/desktop only).
class CrashlyticsService {
  CrashlyticsService._();

  static Future<void> initialize() async {
    if (kIsWeb) return;

    await FirebaseCrashlytics.instance
        .setCrashlyticsCollectionEnabled(!kDebugMode);

    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  static Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  }) async {
    if (kIsWeb) return;
    await FirebaseCrashlytics.instance.recordError(error, stack, fatal: fatal);
  }
}
