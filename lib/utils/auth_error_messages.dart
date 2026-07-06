import 'package:firebase_auth/firebase_auth.dart';
import '../l10n/app_localizations.dart';

/// Maps Firebase Auth error codes to friendly bilingual messages.
String authErrorMessage(
  FirebaseAuthException e,
  AppLocalizations l10n, {
  bool signingUp = false,
  bool resettingPassword = false,
}) {
  switch (e.code) {
    case 'invalid-email':
      return l10n.invalidEmail;
    case 'user-disabled':
      return l10n.authAccountDisabled;
    case 'user-not-found':
    case 'invalid-credential':
    case 'wrong-password':
      return l10n.authWrongCredentials;
    case 'email-already-in-use':
      return l10n.authEmailInUse;
    case 'weak-password':
      return l10n.passwordMin;
    case 'too-many-requests':
      return l10n.authTooManyRequests;
    case 'network-request-failed':
      return l10n.loadError;
    case 'operation-not-allowed':
      return l10n.authNotEnabled;
    default:
      if (resettingPassword) return l10n.resetPasswordFailed;
      return signingUp ? l10n.signUpFailed : l10n.signInFailed;
  }
}
