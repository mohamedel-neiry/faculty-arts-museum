import '../../localization/generated/app_localizations.dart';

/// Validation rules of the administrator sign-in form. Each returns the
/// localised message to show under the field, or null when the value is
/// acceptable; the form is submitted only when every rule returns null.
abstract final class SignInValidators {
  /// Firebase Authentication refuses passwords shorter than this, so no
  /// existing account can have one.
  static const int minPasswordLength = 6;

  /// Something before and after a single `@`, and a dot in the domain.
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? value, AppLocalizations l10n) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return l10n.adminSignInEmailRequired;
    if (!_email.hasMatch(text)) return l10n.adminSignInInvalidEmail;
    return null;
  }

  static String? password(String? value, AppLocalizations l10n) {
    final String text = value ?? '';
    if (text.isEmpty) return l10n.adminSignInPasswordRequired;
    if (text.length < minPasswordLength) return l10n.adminSignInPasswordTooShort(minPasswordLength);
    return null;
  }
}
