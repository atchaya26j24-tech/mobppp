/// Security utilities for input sanitization, CSV formula neutralization,
/// password strength checks, and PII masking.
class InputSanitizer {
  InputSanitizer._();

  static final RegExp _controlChars =
      RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]');
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _hasLetter = RegExp(r'[A-Za-z]');
  static final RegExp _hasDigit = RegExp(r'\d');

  /// Strips control characters, trims, and bounds length.
  static String sanitizeText(String input, {int maxLength = 240}) {
    final cleaned = input.replaceAll(_controlChars, '').trim();
    if (cleaned.length <= maxLength) return cleaned;
    return cleaned.substring(0, maxLength);
  }

  /// Validates an email address format safely.
  static bool isValidEmail(String email) {
    final normalized = email.trim();
    return normalized.isNotEmpty &&
        normalized.length <= 254 &&
        _emailPattern.hasMatch(normalized);
  }

  /// Returns an error message when [password] is too weak, or `null` if valid.
  static String? passwordStrengthIssue(String password) {
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    if (!_hasLetter.hasMatch(password) || !_hasDigit.hasMatch(password)) {
      return 'Password must include at least one letter and one number.';
    }
    return null;
  }

  /// Neutralizes spreadsheet formula injection (CWE-1236) and escapes CSV.
  static String sanitizeCsvCell(String value) {
    var safe = sanitizeText(value, maxLength: 1000);
    if (safe.isNotEmpty &&
        const ['=', '+', '-', '@', '\t', '\r'].contains(safe[0])) {
      safe = "'$safe";
    }
    final escaped = safe.replaceAll('"', '""');
    if (escaped.contains(',') ||
        escaped.contains('"') ||
        escaped.contains('\n')) {
      return '"$escaped"';
    }
    return escaped;
  }

  /// Masks an email address for safe display (e.g. `a***@example.com`).
  static String maskEmail(String email) {
    final trimmed = email.trim();
    final atIndex = trimmed.indexOf('@');
    if (atIndex <= 0) return '***';
    final local = trimmed.substring(0, atIndex);
    final domain = trimmed.substring(atIndex);
    final prefix = local.substring(0, 1);
    return '$prefix***$domain';
  }

  /// Masks a phone number while keeping only the last 4 digits visible.
  static String maskPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length <= 4) return '****';
    final tail = digits.substring(digits.length - 4);
    return '•••• $tail';
  }

  /// Constant-time string comparison to reduce timing side-channel leaks.
  static bool constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
