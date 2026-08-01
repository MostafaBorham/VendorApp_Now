import 'package:nowdelivery_vendor_app/core/validation/email_validator.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';

abstract base class ValueObject<T> {
  const ValueObject(this.value);

  final T value;

  @override
  String toString() => '$runtimeType($value)';
}

final class EmailAddress extends ValueObject<String> {
  EmailAddress._(super.value);

  static EmailAddress parse(String raw) {
    final normalized = raw.trim();
    if (!isValidEmail(normalized)) {
      throw VendorAuthException.validation();
    }
    return EmailAddress._(normalized);
  }
}

final class Password extends ValueObject<String> {
  Password._(super.value);

  static final RegExp _number = RegExp(r'\d');
  static final RegExp _upper = RegExp(r'[A-Z]');
  static final RegExp _lower = RegExp(r'[a-z]');

  /// The single source of truth for the new-password policy. The create-password
  /// form renders these three checks live per-keystroke, and [parse] enforces the
  /// same rule at submit time so field-level and submit-time checks never disagree.
  static bool hasMinLength(String raw) => raw.length >= 8;
  static bool hasNumber(String raw) => _number.hasMatch(raw);
  static bool hasUpperAndLower(String raw) =>
      _upper.hasMatch(raw) && _lower.hasMatch(raw);

  static bool isValid(String raw) =>
      hasMinLength(raw) && hasNumber(raw) && hasUpperAndLower(raw);

  static Password parse(String raw) {
    if (!isValid(raw)) {
      throw VendorAuthException.validation();
    }
    return Password._(raw);
  }
}

final class SaudiPhoneNumber extends ValueObject<String> {
  SaudiPhoneNumber._(super.value);

  static final RegExp _pattern = RegExp(r'^05\d{8}$');
  static final RegExp _nonDigits = RegExp(r'\D+');

  /// Normalizes the shapes the backend and users actually produce — `+966…`,
  /// `00966…`, spaced/dashed digits, a bare `5…` — to the canonical
  /// `05XXXXXXXX` the API stores, instead of rejecting everything but that.
  static String _normalize(String raw) {
    var digits = raw.replaceAll(_nonDigits, '');

    if (digits.startsWith('00966')) {
      digits = digits.substring(5);
    } else if (digits.startsWith('966')) {
      digits = digits.substring(3);
    }

    if (digits.length == 9 && digits.startsWith('5')) {
      digits = '0$digits';
    }

    return digits;
  }

  /// Whether [raw], once normalized, is a valid Saudi mobile number — the
  /// non-throwing counterpart to [parse], for form validation.
  static bool isValid(String raw) => _pattern.hasMatch(_normalize(raw));

  static SaudiPhoneNumber parse(String raw) {
    final digits = _normalize(raw);
    if (!_pattern.hasMatch(digits)) {
      throw VendorAuthException.validation();
    }
    return SaudiPhoneNumber._(digits);
  }
}

final class SessionToken extends ValueObject<String> {
  SessionToken._(super.value);

  static SessionToken parse(String raw) {
    final normalized = raw.trim();
    if (normalized.isEmpty) {
      throw VendorAuthException.invalidCredentials();
    }
    return SessionToken._(normalized);
  }
}

final class VendorId extends ValueObject<int> {
  const VendorId(super.value);

  static VendorId parse(int raw) {
    if (raw <= 0) {
      throw VendorAuthException.server();
    }
    return VendorId(raw);
  }
}

final class OrderId extends ValueObject<String> {
  OrderId._(super.value);

  static OrderId parse(String raw) {
    final normalized = raw.trim();
    if (normalized.isEmpty) {
      throw const FormatException('Order id cannot be empty.');
    }
    return OrderId._(normalized);
  }
}

final class TicketId extends ValueObject<int> {
  const TicketId(super.value);

  static TicketId parse(int raw) {
    if (raw <= 0) {
      throw const FormatException('Ticket id must be greater than zero.');
    }
    return TicketId(raw);
  }
}
