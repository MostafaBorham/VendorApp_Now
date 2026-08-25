import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/exceptions/application_information_exception.dart';
import 'package:nowdelivery_vendor_app/features/notifications/domain/exceptions/vendor_notifications_exception.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/exceptions/vendor_orders_exception.dart';
import 'package:nowdelivery_vendor_app/features/products/domain/exceptions/vendor_products_exception.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/exceptions/vendor_complaints_exception.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/exceptions/vendor_support_tickets_exception.dart';

sealed class AppFailure implements Exception {
  const AppFailure({required this.code, this.message, this.statusCode});

  final String code;
  final String? message;
  final int? statusCode;

  bool get hasMessage => message != null && message!.trim().isNotEmpty;
  bool get isNetworkFailure => this is NetworkFailure;
  bool get isValidationFailure => this is ValidationFailure;
  bool get isUnauthorizedFailure => this is UnauthorizedFailure;
  bool get isConflictFailure => this is ConflictFailure;
  bool get isServerFailure => this is ServerFailure;
  bool get isSuspendedFailure => this is SuspendedFailure;
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure({super.message, super.statusCode})
    : super(code: 'network');
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure({
    required super.code,
    super.message,
    super.statusCode,
  });
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure({super.message, super.statusCode})
    : super(code: 'unauthorized');
}

final class ConflictFailure extends AppFailure {
  const ConflictFailure({super.message, super.statusCode})
    : super(code: 'conflict');
}

final class ServerFailure extends AppFailure {
  const ServerFailure({required super.code, super.message, super.statusCode});
}

final class SuspendedFailure extends AppFailure {
  const SuspendedFailure({super.message, super.statusCode})
    : super(code: VendorAuthException.suspendedCode);
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure({super.message, super.statusCode})
    : super(code: 'unknown');
}

AppFailure mapToAppFailure(Object error) {
  if (error is AppFailure) {
    return error;
  }

  if (error is VendorAuthException) {
    switch (error.code) {
      case VendorAuthException.networkCode:
        return NetworkFailure(message: error.message);
      case VendorAuthException.validationCode:
      case VendorAuthException.invalidOtpCode:
      case VendorAuthException.invalidCredentialsCode:
      case VendorAuthException.mustChangePasswordCode:
      case VendorAuthException.rateLimitedCode:
      case VendorAuthException.vendorOnlyCode:
        return ValidationFailure(code: error.code, message: error.message);
      case VendorAuthException.suspendedCode:
        return SuspendedFailure(message: error.message, statusCode: 423);
      case VendorAuthException.serverCode:
        return ServerFailure(
          code: error.code,
          message: error.message,
          statusCode: 500,
        );
    }
  }

  if (error is VendorOrdersException) {
    switch (error.kind) {
      case VendorOrdersFailureKind.network:
        return NetworkFailure(message: error.message);
      case VendorOrdersFailureKind.unauthenticated:
        return UnauthorizedFailure(
          message: error.message,
          statusCode: error.statusCode,
        );
      case VendorOrdersFailureKind.validation:
        return ValidationFailure(
          code: 'orders_validation',
          message: error.message,
          statusCode: error.statusCode,
        );
      case VendorOrdersFailureKind.server:
        return ServerFailure(
          code: 'orders_server',
          message: error.message,
          statusCode: error.statusCode,
        );
      case VendorOrdersFailureKind.unknown:
        return UnknownFailure(
          message: error.message,
          statusCode: error.statusCode,
        );
    }
  }

  if (error is VendorProductsException) {
    if (error.isNetworkFailure) {
      return NetworkFailure(message: error.message);
    }
    if (error.statusCode == 409) {
      return ConflictFailure(message: error.message, statusCode: 409);
    }
    if (error.statusCode == 401) {
      return UnauthorizedFailure(message: error.message, statusCode: 401);
    }
    if (error.statusCode != null && error.statusCode! >= 500) {
      return ServerFailure(
        code: 'products_server',
        message: error.message,
        statusCode: error.statusCode,
      );
    }
    return UnknownFailure(message: error.message, statusCode: error.statusCode);
  }

  if (error is VendorComplaintsException) {
    switch (error.kind) {
      case VendorComplaintsFailureKind.network:
        return NetworkFailure(message: error.message);
      case VendorComplaintsFailureKind.validation:
        return ValidationFailure(
          code: 'complaints_validation',
          message: error.message,
          statusCode: error.statusCode,
        );
      case VendorComplaintsFailureKind.server:
        return ServerFailure(
          code: 'complaints_server',
          message: error.message,
          statusCode: error.statusCode,
        );
      case VendorComplaintsFailureKind.unknown:
        return UnknownFailure(
          message: error.message,
          statusCode: error.statusCode,
        );
    }
  }

  if (error is VendorSupportTicketsException) {
    if (error.isNetworkFailure) {
      return NetworkFailure(message: error.message);
    }
    if (error.statusCode == 401) {
      return UnauthorizedFailure(message: error.message, statusCode: 401);
    }
    if (error.statusCode == 422) {
      return ValidationFailure(
        code: 'support_tickets_validation',
        message: error.message,
        statusCode: error.statusCode,
      );
    }
    if (error.statusCode != null && error.statusCode! >= 500) {
      return ServerFailure(
        code: 'support_tickets_server',
        message: error.message,
        statusCode: error.statusCode,
      );
    }
    return UnknownFailure(message: error.message, statusCode: error.statusCode);
  }

  if (error is ApplicationInformationException) {
    switch (error.kind) {
      case ApplicationInformationFailureKind.network:
        return NetworkFailure(statusCode: error.statusCode);
      case ApplicationInformationFailureKind.server:
        return ServerFailure(
          code: 'legal_content_server',
          statusCode: error.statusCode,
        );
      case ApplicationInformationFailureKind.unknown:
        return UnknownFailure(statusCode: error.statusCode);
    }
  }

  if (error is VendorNotificationsException) {
    switch (error.kind) {
      case VendorNotificationsFailureKind.network:
        return NetworkFailure(message: error.message);
      case VendorNotificationsFailureKind.unauthenticated:
        return UnauthorizedFailure(
          message: error.message,
          statusCode: error.statusCode,
        );
      case VendorNotificationsFailureKind.validation:
        return ValidationFailure(
          code: 'notifications_validation',
          message: error.message,
          statusCode: error.statusCode,
        );
      case VendorNotificationsFailureKind.server:
        return ServerFailure(
          code: 'notifications_server',
          message: error.message,
          statusCode: error.statusCode,
        );
      case VendorNotificationsFailureKind.unknown:
        return UnknownFailure(
          message: error.message,
          statusCode: error.statusCode,
        );
    }
  }

  return const UnknownFailure();
}
