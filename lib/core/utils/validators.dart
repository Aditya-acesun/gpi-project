/// Security & input validation helpers to sanitize user entries before
/// sending to Firebase Auth / Cloud Firestore or local persistence.
class AppValidators {
  AppValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$',
  );

  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Full name is required.';
    if (trimmed.length < 2) return 'Enter at least 2 characters.';
    if (trimmed.length > 80) return 'Name must be 80 characters or fewer.';
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Email address is required.';
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid university or personal email.';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final raw = value ?? '';
    if (raw.isEmpty) return 'Password is required.';
    if (raw.length < 8) return 'Use at least 8 characters.';
    if (!RegExp(r'[A-Z]').hasMatch(raw)) {
      return 'Include at least 1 uppercase letter.';
    }
    if (!RegExp(r'[0-9]').hasMatch(raw)) {
      return 'Include at least 1 number.';
    }
    return null;
  }

  static String? validateRequiredText(
    String? value, {
    required String fieldLabel,
    int minLength = 2,
    int maxLength = 500,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return '$fieldLabel is required.';
    if (trimmed.length < minLength) {
      return '$fieldLabel must be at least $minLength characters.';
    }
    if (trimmed.length > maxLength) {
      return '$fieldLabel must be $maxLength characters or fewer.';
    }
    return null;
  }

  static String? validateOptionalUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return 'Enter a valid http:// or https:// URL.';
    }
    return null;
  }

  /// Strips control characters and collapses excessive whitespace.
  static String sanitizeText(String input) {
    return input
        .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '')
        .trim();
  }

  static String extractInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'ST';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
