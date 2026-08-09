import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';

/// Broad classification of why an [ApplicationInformationException] was thrown,
/// derived from its [ApplicationInformationException.statusCode]. Lets the UI
/// show a different message for "you're offline" versus "something went wrong
/// on our end" instead of one generic error for every failure — mirrors
/// `VendorOrdersFailureKind`.
enum ApplicationInformationFailureKind {
  /// The request never reached the backend at all (offline, DNS, timeout) —
  /// [ApplicationInformationException.statusCode] is null.
  network,

  /// The backend itself failed (5xx).
  server,

  /// Any other non-success status, or a response that didn't parse into the
  /// shape expected.
  unknown,
}

/// Thrown when fetching the vendor app's Privacy Policy / Terms & Conditions
/// content fails — either the request itself failed (network/timeout) or the
/// backend didn't return a usable response.
class ApplicationInformationException implements Exception {
  const ApplicationInformationException([this.statusCode])
    : isTransportFailure = false;

  const ApplicationInformationException.transportFailure()
    : statusCode = null,
      isTransportFailure = true;

  /// The backend's HTTP status, when the exception came from a rejected
  /// response rather than a transport failure. Null when the request never
  /// got a response at all, or the response didn't parse into the expected
  /// shape.
  final int? statusCode;

  final bool isTransportFailure;

  ApplicationInformationFailureKind get kind {
    if (isTransportFailure) return ApplicationInformationFailureKind.network;

    final code = statusCode;
    // A null status code here (not a transport failure, so a response did
    // come back) only ever means the backend returned something that didn't
    // parse into the expected shape — a malformed/unexpected response body,
    // not a legitimate rejection of the request. That's the backend's fault
    // exactly like a 5xx is, so it gets the same treatment (including
    // ApplicationInformationRepositoryImpl falling back to cached content)
    // rather than being lumped in with a genuine 4xx that has its own real
    // status code.
    if (code == null) return ApplicationInformationFailureKind.server;
    if (code >= 500) return ApplicationInformationFailureKind.server;
    return ApplicationInformationFailureKind.unknown;
  }

  bool get isNetworkFailure =>
      kind == ApplicationInformationFailureKind.network;
  bool get isServerFailure => kind == ApplicationInformationFailureKind.server;
}

/// Whether an `AsyncValue.error`'s error object is a server-side
/// [ApplicationInformationException] — shared between `FaqScreen` and
/// `LegalDocumentScreen`'s otherwise-identical error branches, both of which
/// need to pick a server-specific message apart from a generic one.
bool isApplicationInformationServerFailure(Object? error) =>
    (error is ApplicationInformationException && error.isServerFailure) ||
    (error is AppFailure && error.isServerFailure);
