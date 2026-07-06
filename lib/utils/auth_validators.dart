/// Shared validators for login / signup forms.
class AuthValidators {
  AuthValidators._();

  static final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? email(String? value, String invalidMessage) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return invalidMessage;
    if (!_emailRegex.hasMatch(v)) return invalidMessage;
    return null;
  }

  static String? password(String? value, String minMessage) {
    if (value == null || value.length < 6) return minMessage;
    return null;
  }

  static String? requiredText(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  static String? confirmPassword(
    String? value,
    String password,
    String mismatchMessage,
  ) {
    if (value != password) return mismatchMessage;
    return null;
  }
}
