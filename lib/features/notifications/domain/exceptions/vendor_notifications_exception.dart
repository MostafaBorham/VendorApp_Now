enum VendorNotificationsFailureKind {
  network,
  unauthenticated,
  validation,
  server,
  unknown,
}

class VendorNotificationsException implements Exception {
  const VendorNotificationsException([this.message, this.statusCode])
    : isTransportFailure = false;

  const VendorNotificationsException.transportFailure([this.message])
    : statusCode = null,
      isTransportFailure = true;

  const VendorNotificationsException.unauthorized()
    : message = 'Unauthorized',
      statusCode = 401,
      isTransportFailure = false;

  const VendorNotificationsException.notificationNotFound()
    : message = 'Notification not found',
      statusCode = 404,
      isTransportFailure = false;

  const VendorNotificationsException.serverFailure()
    : message = 'Server error',
      statusCode = 500,
      isTransportFailure = false;

  const VendorNotificationsException.validationFailure(this.message)
    : statusCode = 422,
      isTransportFailure = false;

  VendorNotificationsException.unknown(Object? error)
    : message = error?.toString(),
      statusCode = null,
      isTransportFailure = false;

  final String? message;
  final int? statusCode;
  final bool isTransportFailure;

  VendorNotificationsFailureKind get kind {
    if (isTransportFailure) {
      return VendorNotificationsFailureKind.network;
    }

    final code = statusCode;
    if (code == null) {
      return VendorNotificationsFailureKind.unknown;
    }
    if (code == 401) {
      return VendorNotificationsFailureKind.unauthenticated;
    }
    if (code == 400 || code == 422) {
      return VendorNotificationsFailureKind.validation;
    }
    if (code >= 500) {
      return VendorNotificationsFailureKind.server;
    }
    return VendorNotificationsFailureKind.unknown;
  }

  bool get isNetworkFailure => kind == VendorNotificationsFailureKind.network;
}
