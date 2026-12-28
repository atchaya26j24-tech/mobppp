import 'package:dropora/core/security/input_sanitizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InputSanitizer', () {
    test('strips control characters and enforces max length', () {
      expect(
        InputSanitizer.sanitizeText('  Hello\x00World\x07  '),
        'HelloWorld',
      );
      expect(
        InputSanitizer.sanitizeText('abcdefghij', maxLength: 5),
        'abcde',
      );
    });

    test('validates emails and checks password strength', () {
      expect(InputSanitizer.isValidEmail('user@example.com'), isTrue);
      expect(InputSanitizer.isValidEmail('bad-email'), isFalse);

      expect(InputSanitizer.passwordStrengthIssue('12345'), isNotNull);
      expect(InputSanitizer.passwordStrengthIssue('onlyletters'), isNotNull);
      expect(InputSanitizer.passwordStrengthIssue('12345678'), isNotNull);
      expect(InputSanitizer.passwordStrengthIssue('secret123'), isNull);
    });

    test('neutralizes CSV formula injection (CWE-1236) and escapes quotes', () {
      expect(InputSanitizer.sanitizeCsvCell('=SUM(A1:A2)'), "'=SUM(A1:A2)");
      expect(InputSanitizer.sanitizeCsvCell('+cmd|calc'), "'+cmd|calc");
      expect(InputSanitizer.sanitizeCsvCell('-1+2'), "'-1+2");
      expect(InputSanitizer.sanitizeCsvCell('@evil'), "'@evil");
      expect(
        InputSanitizer.sanitizeCsvCell('Ward 4, "North"'),
        '"Ward 4, ""North"""',
      );
    });

    test('masks email, phone, and compares strings in constant time', () {
      expect(InputSanitizer.maskEmail('atchaya@example.com'), 'a***@example.com');
      expect(InputSanitizer.maskEmail('invalid'), '***');
      expect(InputSanitizer.maskPhone('+91 98400 11223'), '•••• 1223');
      expect(InputSanitizer.constantTimeEquals('abc123', 'abc123'), isTrue);
      expect(InputSanitizer.constantTimeEquals('abc123', 'abc124'), isFalse);
      expect(InputSanitizer.constantTimeEquals('abc', 'abcd'), isFalse);
    });
  });
}
