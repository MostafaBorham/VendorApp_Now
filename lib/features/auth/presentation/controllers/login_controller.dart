import 'package:flutter/foundation.dart';

import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';

import '../../domain/usecases/auth_use_cases.dart';
import '../../domain/contracts/vendor_auth_repository.dart';
import '../../domain/exceptions/vendor_auth_exception.dart';
import '../../domain/models/vendor_session.dart';

class LoginController extends ChangeNotifier {
  LoginController({
    LoginVendorUseCase? loginUseCase,
    VendorAuthRepositoryContract? repository,
  }) : assert(loginUseCase != null || repository != null),
       _loginUseCase = loginUseCase ?? LoginVendorUseCase(repository!);

  final LoginVendorUseCase _loginUseCase;

  bool _isSubmitting = false;
  AppFailure? _error;
  bool _disposed = false;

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
    notifyListeners();

    try {
      final result = await _loginUseCase(
        email: EmailAddress.parse(email),
        password: password,
        remember: remember,
      );

      if (!result.isSuccess) {
        final failure = result.failureOrNull ?? const UnknownFailure();
        _error = failure is UnknownFailure
            ? const ServerFailure(code: VendorAuthException.serverCode)
            : failure;
        return null;
      }

      return result.dataOrNull;
    } catch (error) {
      final failure = mapToAppFailure(error);
      _error = failure is UnknownFailure
          ? const ServerFailure(code: VendorAuthException.serverCode)
          : failure;
      return null;
    } finally {
      _isSubmitting = false;
      // The screen (and this controller, if it owns one per-screen) may
      // have been disposed while the request above was in flight — e.g. a
      // session-expiry redirect firing concurrently. Calling
      // notifyListeners() on an already-disposed ChangeNotifier asserts in
      // debug/profile builds and is an unhandled error otherwise.
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  void clearError() {
    if (_error == null) {
      return;
    }

    _error = null;
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
