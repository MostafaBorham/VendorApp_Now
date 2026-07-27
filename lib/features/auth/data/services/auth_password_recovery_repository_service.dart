import 'package:nowdelivery_vendor_app/features/auth/data/datasources/vendor_auth_remote_data_source.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/support/vendor_auth_error_mapper.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';

import 'auth_repository_response_parser.dart';

class AuthPasswordRecoveryRepositoryService {
  const AuthPasswordRecoveryRepositoryService({
    required this._remote,
    required this._responseParser,
  });

  final VendorAuthRemoteDataSource _remote;
  final AuthRepositoryResponseParser _responseParser;

  Future<void> requestPasswordResetOtp({required String email}) async {
    final response = await _remote.requestPasswordResetOtp(email);

    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(
        response.statusCode,
        response.body,
      );
    }

    if (!_responseParser.hasRecognizedSuccessPayload(response.body)) {
      throw VendorAuthException.server();
    }
  }

  Future<String> verifyPasswordResetOtp({
    required String email,
    required String code,
  }) async {
    final response = await _remote.verifyPasswordResetOtp(
      email: email,
      code: code,
    );

    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(
        response.statusCode,
        response.body,
      );
    }

    return _responseParser.extractResetToken(response);
  }

  Future<void> resetPassword({
    required String email,
    required String resetToken,
    required String password,
  }) async {
    final response = await _remote.resetPassword(
      email: email,
      resetToken: resetToken,
      password: password,
    );

    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(
        response.statusCode,
        response.body,
      );
    }
  }
}
