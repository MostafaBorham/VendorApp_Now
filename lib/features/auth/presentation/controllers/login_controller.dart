import 'package:flutter/foundation.dart';

import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/request_tracking_change_notifier.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';

import '../../domain/usecases/auth_use_cases.dart';
import '../../domain/contracts/vendor_auth_repository.dart';
import '../../domain/exceptions/vendor_auth_exception.dart';
import '../../domain/models/vendor_session.dart';
import 'auth_action_executor.dart';

class LoginController extends ChangeNotifier with RequestTrackingChangeNotifier {
  LoginController({
    LoginVendorUseCase? loginUseCase,
    VendorAuthRepositoryContract? repository,
  }) : assert(loginUseCase != null || repository != null),
       _loginUseCase = loginUseCase ?? LoginVendorUseCase(repository!);

  final LoginVendorUseCase _loginUseCase;

  bool _isSubmitting = false;
  AppFailure? _error;

  bool get isSubmitting => _isSubmitting;
  AppFailure? get error => _error;

  Future<VendorSession?> login({
    required String email,
    required String password,
    bool remember = false,
  }) async {
    if (_isSubmitting) {
      return null;
    }

    _isSubmitting = true;
    _error = null;
    notifyListenersIfActive();

    try {
      final outcome = await AuthActionExecutor.execute<VendorSession>(
        action: () => _loginUseCase(
          email: EmailAddress.parse(email),
          password: password,
          remember: remember,
        ),
        normalizeFailure: _normalizeFailure,
      );
      if (!outcome.isSuccess) {
        _error = outcome.failure;
        return null;
      }

      return outcome.data;
    } finally {
      _isSubmitting = false;
      notifyListenersIfActive();
    }
  }

  static AppFailure _normalizeFailure(AppFailure failure) {
    return failure is UnknownFailure
        ? const ServerFailure(code: VendorAuthException.serverCode)
        : failure;
  }

  void clearError() {
    if (_error == null) {
      return;
    }

    _error = null;
    notifyListenersIfActive();
  }
}
