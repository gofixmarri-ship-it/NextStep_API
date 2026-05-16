class Validators {
  static String? requiredText(String? value) => value == null || value.trim().isEmpty ? 'Required' : null;
  static String? password(String? value) => value != null && value.length >= 8 ? null : 'Use at least 8 characters';
}
