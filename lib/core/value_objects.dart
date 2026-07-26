import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';

abstract base class ValueObject<T> {
  const ValueObject(this.value);

  final T value;

  @override
  String toString() => '$runtimeType($value)';
}

final class EmailAddress extends ValueObject<String> {
  EmailAddress._(super.value);

  static final RegExp _pattern = RegExp(
    r"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$",
    caseSensitive: false,
  );

  static EmailAddress parse(String raw) {
    final normalized = raw.trim();
    if (!_pattern.hasMatch(normalized)) {
      throw VendorAuthException.validation();
    }
    return EmailAddress._(normalized);
  }
}

final class SaudiPhoneNumber extends ValueObject<String> {
  SaudiPhoneNumber._(super.value);

  static final RegExp _pattern = RegExp(r'^05\d{8}$');

  static SaudiPhoneNumber parse(String raw) {
    final normalized = raw.trim();
    if (!_pattern.hasMatch(normalized)) {
      throw VendorAuthException.validation();
    }
    return SaudiPhoneNumber._(normalized);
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
