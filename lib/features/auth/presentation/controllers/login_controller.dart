import 'package:flutter/foundation.dart';

import '../../data/models/vendor_session.dart';
import '../../data/repositories/vendor_auth_repository.dart';
import '../../domain/exceptions/vendor_auth_exception.dart';

class LoginController extends ChangeNotifier {
  LoginController({VendorAuthRepository? repository})
    : _repository = repository ?? VendorAuthRepository();

  final VendorAuthRepository _repository;

  bool _isSubmitting = false;
  VendorAuthException? _error;

  bool get isSubmitting => _isSubmitting;
  VendorAuthException? get error => _error;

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
      return await _repository.login(
        email: email,
        password: password,
        remember: remember,
      );
    } on VendorAuthException catch (error) {
      _error = error;
      return null;
    } catch (_) {
      _error = VendorAuthException.server();
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_error == null) {
      return;
    }

    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }
}
