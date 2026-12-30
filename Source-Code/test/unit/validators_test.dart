import 'package:flutter_test/flutter_test.dart';
import 'package:refundia/utils/validators.dart';

void main() {
  group('Validators.name', () {
    test('requires a non-empty name', () {
      expect(Validators.name(null), 'Name is required.');
      expect(Validators.name(''), 'Name is required.');
      expect(Validators.name('   '), 'Name is required.');
    });

    test('rejects names shorter than two characters after trimming', () {
      expect(
        Validators.name(' A '),
        'Name must be at least 2 characters.',
      );
    });

    test('accepts trimmed names with at least two characters', () {
      expect(Validators.name('Asha'), isNull);
      expect(Validators.name('  Asha Demo  '), isNull);
      expect(Validators.name('A B'), isNull);
    });
  });

  group('Validators.email', () {
    test('requires a non-empty email', () {
      expect(Validators.email(null), 'Email is required.');
      expect(Validators.email(''), 'Email is required.');
      expect(Validators.email('   '), 'Email is required.');
    });

    test('accepts trimmed valid email addresses', () {
      expect(Validators.email('asha@example.com'), isNull);
      expect(Validators.email('  ASHA@Example.COM  '), isNull);
      expect(Validators.email('user+tag@sub.example.co.in'), isNull);
      expect(Validators.email('first.last@example-domain.com'), isNull);
    });

    test('rejects malformed email addresses', () {
      const invalidEmails = [
        'not-an-email',
        'missing-at.example.com',
        '@example.com',
        'asha@',
        'asha@example',
        'asha@example.com.',
        'asha@.example.com',
        'asha@example..com',
        'asha..demo@example.com',
        'asha.@example.com',
        '.asha@example.com',
        'asha@@example.com',
        'asha demo@example.com',
        'asha@example com',
      ];

      for (final email in invalidEmails) {
        expect(
          Validators.email(email),
          'Enter a valid email address.',
          reason: 'Expected "$email" to be rejected.',
        );
      }
    });
  });

  group('Validators.password', () {
    test('requires a non-empty password', () {
      expect(Validators.password(null), 'Password is required.');
      expect(Validators.password(''), 'Password is required.');
    });

    test('accepts any non-empty password by default', () {
      expect(Validators.password('1'), isNull);
      expect(Validators.password('secret123'), isNull);
    });

    test('enforces a custom minimum length', () {
      expect(
        Validators.password('12345', minLength: 6),
        'Password must be at least 6 characters.',
      );
      expect(Validators.password('123456', minLength: 6), isNull);
    });

    test('does not trim password characters', () {
      expect(
        Validators.password('   ', minLength: 6),
        'Password must be at least 6 characters.',
      );
      expect(Validators.password('  abc ', minLength: 6), isNull);
    });
  });
}
