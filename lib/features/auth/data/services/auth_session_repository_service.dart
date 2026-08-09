import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/datasources/vendor_auth_remote_data_source.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/mappers/vendor_auth_error_mapper.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/entities/vendor_session.dart';

import 'auth_repository_response_parser.dart';
import 'auth_session_guard.dart';

class AuthSessionRepositoryService {
  const AuthSessionRepositoryService({
    required this._remote,
    required this._sessionGuard,
    required this._responseParser,
  });

  final VendorAuthRemoteDataSource _remote;
  final AuthSessionGuard _sessionGuard;
  final AuthRepositoryResponseParser _responseParser;

  Future<VendorSession> login({
    required String email,
    required String password,
    required bool remember,
  }) async {
    final response = await _remote.login(
      email: email,
      password: password,
      remember: remember,
    );

    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(
        response.statusCode,
        response.body,
      );
    }

    final token = _responseParser.extractLoginToken(response);
    await _sessionGuard.storeSession(token);
    return _responseParser.mapSession(payload: response.body, token: token);
  }

  Future<VendorSession?> restoreSession() async {
    final token = await _sessionGuard.readToken();
    final actorType = await _sessionGuard.readActorType();
    if (token == null ||
        token.isEmpty ||
        actorType != _responseParser.actorType) {
      await _sessionGuard.clearSession();
      return null;
    }

    final response = await _remote.fetchProfile(token);
    if (response.statusCode == 401 || response.statusCode == 423) {
      await _sessionGuard.clearSession();
      if (response.statusCode == 401) {
        return null;
      }
    }

    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(
        response.statusCode,
        response.body,
      );
    }

    return _responseParser.mapSession(payload: response.body, token: token);
  }

  Future<void> changeAuthenticatedPassword({required String password}) async {
    final token = await _sessionGuard.requireToken();
    final response = await _remote.changePassword(
      token: token,
      password: password,
    );

    if (!response.isSuccess) {
      await _sessionGuard.expireIfUnauthorized(response.statusCode);
      VendorAuthErrorMapper.throwFromResponse(
        response.statusCode,
        response.body,
      );
    }

    final newToken =
        response.cookies[VendorAuthRemoteDataSource.dashboardTokenCookie];
    if (newToken == null || newToken.isEmpty) {
      throw VendorAuthException.server();
    }

    await _sessionGuard.storeSession(newToken);
  }

  Future<void> updateStoreStatus(bool isOpen) async {
    final token = await _sessionGuard.requireToken();
    final response = await _remote.updateStoreStatus(
      token: token,
      isOpen: isOpen,
    );

    if (await _sessionGuard.expireIfUnauthorized(response.statusCode)) {
      throw VendorAuthException.invalidCredentials();
    }

    if (!response.isSuccess) {
      _responseParser.throwUpdateStoreStatusFailure(response);
    }
  }

  Future<void> logout() async {
    final token = await _sessionGuard.readToken();

    try {
      if (token != null && token.isNotEmpty) {
        final response = await _remote.logout(token);
        if (response.statusCode != 401 && !response.isSuccess) {
          VendorAuthErrorMapper.throwFromResponse(
            response.statusCode,
            response.body,
          );
        }
      }
    } on VendorAuthException catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason:
            'AuthSessionRepositoryService.logout: remote revocation failed, '
            'proceeding with local logout',
      );
    } finally {
      await _sessionGuard.clearSession();
    }
  }
}
