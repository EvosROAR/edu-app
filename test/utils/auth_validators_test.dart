import 'package:edu_app/utils/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const invalidEmail = 'Invalid email';
  const minPassword = 'Min 6 chars';
  const required = 'Required';
  const mismatch = 'Mismatch';

  group('AuthValidators.email', () {
    test('rejects empty', () {
      expect(AuthValidators.email('', invalidEmail), invalidEmail);
      expect(AuthValidators.email(null, invalidEmail), invalidEmail);
    });

    test('rejects malformed addresses', () {
      expect(AuthValidators.email('not-an-email', invalidEmail), invalidEmail);
    });

    test('accepts valid email', () {
      expect(AuthValidators.email('user@example.com', invalidEmail), isNull);
    });
  });

  group('AuthValidators.password', () {
    test('rejects short passwords', () {
      expect(AuthValidators.password('12345', minPassword), minPassword);
    });

    test('accepts 6+ characters', () {
      expect(AuthValidators.password('123456', minPassword), isNull);
    });
  });

  group('AuthValidators.requiredText', () {
    test('rejects blank', () {
      expect(AuthValidators.requiredText('  ', required), required);
    });

    test('accepts non-empty', () {
      expect(AuthValidators.requiredText('Ada', required), isNull);
    });
  });

  group('AuthValidators.confirmPassword', () {
    test('rejects mismatch', () {
      expect(
        AuthValidators.confirmPassword('abc', 'xyz', mismatch),
        mismatch,
      );
    });

    test('accepts match', () {
      expect(
        AuthValidators.confirmPassword('abc', 'abc', mismatch),
        isNull,
      );
    });
  });
}
