import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/session/app_session_coordinator.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/usecases/auth_use_cases.dart';

class MoreLogoutOutcome {
  const MoreLogoutOutcome({required this.shouldShowRemoteFailureMessage});

  final bool shouldShowRemoteFailureMessage;
}

class MoreLogoutCoordinator {
  const MoreLogoutCoordinator({
    required this._logoutUseCase,
    required this._sessionCoordinator,
  });

  final LogoutVendorUseCase _logoutUseCase;
  final AppSessionCoordinator _sessionCoordinator;

  Future<MoreLogoutOutcome> execute() async {
    var shouldShowRemoteFailureMessage = false;

    try {
      final result = await _logoutUseCase.call();
      final failure = result.failureOrNull;
      if (failure != null) {
        shouldShowRemoteFailureMessage = true;
        CrashReporter.recordError(
          failure,
          StackTrace.current,
          reason: 'MoreLogoutCoordinator.execute',
        );
      }
    } catch (error, stack) {
      shouldShowRemoteFailureMessage = true;
      CrashReporter.recordError(
        error,
        stack,
        reason: 'MoreLogoutCoordinator.execute',
      );
    }

    await _sessionCoordinator.completeLocalLogout();

    return MoreLogoutOutcome(
      shouldShowRemoteFailureMessage: shouldShowRemoteFailureMessage,
    );
  }
}
