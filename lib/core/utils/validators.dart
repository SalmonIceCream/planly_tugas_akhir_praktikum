import '../../l10n/l10n.dart';

/// Validator sederhana untuk TextFormField.
class Validators {
  Validators._();

  static String? required(String? v, [String label = 'Field']) =>
      (v == null || v.trim().isEmpty) ? l10n.fieldRequired(label) : null;

  static String? email(String? v) {
    final r = required(v, 'Email');
    if (r != null) return r;
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim());
    return ok ? null : l10n.invalidEmail;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return l10n.fieldRequired('Password');
    return v.length < 6 ? l10n.min6Chars : null;
  }
}// Validators Placeholder
