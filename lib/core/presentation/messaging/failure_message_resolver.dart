import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';

class FailureMessageSet {
  const FailureMessageSet({
    required this.genericMessage,
    required this.networkMessage,
    this.serverMessage,
    this.validationMessage,
    this.unauthorizedMessage,
    this.conflictMessage,
    this.suspendedMessage,
    this.preferBackendMessage = true,
  });

  final String genericMessage;
  final String networkMessage;
  final String? serverMessage;
  final String? validationMessage;
  final String? unauthorizedMessage;
  final String? conflictMessage;
  final String? suspendedMessage;
  final bool preferBackendMessage;
}

String resolveFailureMessage(Object? error, FailureMessageSet messages) {
  final failure = error == null ? const UnknownFailure() : mapToAppFailure(error);

  if (messages.preferBackendMessage &&
      failure.hasMessage &&
      !failure.isNetworkFailure) {
    return failure.message!;
  }

  if (failure.isNetworkFailure) {
    return messages.networkMessage;
  }

  if (failure.isSuspendedFailure && messages.suspendedMessage != null) {
    return messages.suspendedMessage!;
  }

  if (failure.isUnauthorizedFailure && messages.unauthorizedMessage != null) {
    return messages.unauthorizedMessage!;
  }

  if (failure.isConflictFailure && messages.conflictMessage != null) {
    return messages.conflictMessage!;
  }

  if (failure.isValidationFailure && messages.validationMessage != null) {
    return messages.validationMessage!;
  }

  if (failure.isServerFailure && messages.serverMessage != null) {
    return messages.serverMessage!;
  }

  return messages.genericMessage;
}
