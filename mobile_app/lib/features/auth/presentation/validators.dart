import 'package:flutter/widgets.dart';

import '../../../../core/l10n/app_localizations.dart';

/// Client-side checks (fast feedback). The backend validates again and its
/// message is shown if it disagrees.
class Validators {
  Validators._();

  static String? required(BuildContext c, String? v) =>
      (v == null || v.trim().isEmpty) ? c.tr('required') : null;

  static String? email(BuildContext c, String? v) {
    if (required(c, v) != null) return c.tr('required');
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim())
        ? null
        : c.tr('invalid_email');
  }

  static String? name(BuildContext c, String? v) {
    if (required(c, v) != null) return c.tr('required');
    return v!.trim().length < 3 ? c.tr('name_min') : null;
  }

  /// Login: only length (do not reveal the strength rules there).
  static String? password(BuildContext c, String? v) {
    if (v == null || v.isEmpty) return c.tr('required');
    return v.length < 8 ? c.tr('password_min') : null;
  }

  /// Signup: same rules as the backend (upper, lower, digit, symbol).
  static String? strongPassword(BuildContext c, String? v) {
    final base = password(c, v);
    if (base != null) return base;
    final ok = RegExp(r'[A-Z]').hasMatch(v!) &&
        RegExp(r'[a-z]').hasMatch(v) &&
        RegExp(r'\d').hasMatch(v) &&
        RegExp(r'[^A-Za-z0-9\s]').hasMatch(v);
    return ok ? null : c.tr('password_strong');
  }

  static String? otp(BuildContext c, String? v) =>
      RegExp(r'^\d{6}$').hasMatch(v?.trim() ?? '') ? null : c.tr('otp_invalid');
}
