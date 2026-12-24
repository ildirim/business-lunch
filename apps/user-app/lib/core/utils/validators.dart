import '../l10n/l10n.dart';

/// Form validators mirroring the API's rules (so most mistakes are caught before a request).
class Validators {
  Validators(this.l);
  final AppLocalizations l;

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _phone = RegExp(r'^\+[1-9]\d{7,14}$');

  String? required(String? v) => (v == null || v.trim().isEmpty) ? l.validationRequired : null;

  String? email(String? v) => required(v) ?? (_email.hasMatch(v!.trim()) ? null : l.validationEmail);

  String? phone(String? v) => required(v) ?? (_phone.hasMatch(normalizePhone(v!)) ? null : l.validationPhone);

  String? password(String? v) {
    if (v == null || v.length < 10 || v.length > 128 || !RegExp('[A-Za-z]').hasMatch(v) || !RegExp(r'\d').hasMatch(v)) return l.validationPassword;
    return null;
  }

  String? invitation(String? v) => required(v) ?? (v!.trim().length == 10 ? null : l.validationInvitationCode);

  String? sixDigits(String? v) => RegExp(r'^\d{6}$').hasMatch(v?.trim() ?? '') ? null : l.validationCode;

  /// Removes spaces, dashes and brackets: "+994 (50) 123-45-67" → "+994501234567".
  static String normalizePhone(String v) => v.replaceAll(RegExp(r'[\s\-()]'), '');
}
