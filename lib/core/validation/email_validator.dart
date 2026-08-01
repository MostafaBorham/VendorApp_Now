/// The single email-validity rule for the whole app: a real 2+ letter TLD and
/// the standard local/domain character set, capped at the RFC 5321 length of
/// 254. Both the form-field validators and the `EmailAddress` value object go
/// through here so field-level and submit-time checks never disagree.
bool isValidEmail(String value) {
  if (value.isEmpty || value.length > 254) return false;
  return _emailPattern.hasMatch(value);
}

final RegExp _emailPattern = RegExp(
  r"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$",
  caseSensitive: false,
);
