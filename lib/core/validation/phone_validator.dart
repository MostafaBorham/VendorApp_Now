import 'package:flutter/services.dart';

/// The single mobile-input rule for the whole app: digits only, capped at the
/// 10 a Saudi number has (`SaudiPhoneNumber`'s `05XXXXXXXX`). Shared by the
/// suggestions form's mobile field and the edit-profile phone field.
///
/// The cap means the `+966…`/`00966…` shapes `SaudiPhoneNumber.parse` still
/// normalizes can no longer be typed or pasted in full — the local `05…` form
/// is the only thing that fits.
final List<TextInputFormatter> phoneInputFormatters = [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(10),
];
