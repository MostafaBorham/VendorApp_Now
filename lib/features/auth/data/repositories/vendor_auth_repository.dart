// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';
import 'package:nowdelivery_vendor_app/core/session/session_expiry_handler.dart';

import '../datasources/vendor_auth_remote_data_source.dart';
import '../mappers/vendor_session_mapper.dart';
import '../support/vendor_auth_error_mapper.dart';
import '../../domain/contracts/vendor_auth_repository.dart';
import '../../domain/contracts/vendor_session_store.dart';
import '../../domain/exceptions/vendor_auth_exception.dart';
import '../../domain/models/vendor_session.dart';

class VendorAuthRepository implements VendorAuthRepositoryContract {
  VendorAuthRepository({
    VendorAuthRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
    SessionExpiryHandler? onSessionExpired,
  }) : _remote = remoteDataSource ?? VendorAuthRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService(),
       _onSessionExpired = onSessionExpired;

  static const String _vendorActorType = 'vendor';

  final VendorAuthRemoteDataSource _remote;
  final VendorSessionStore _localStorage;
  final SessionExpiryHandler? _onSessionExpired;

  @override
  Future<VendorSession> login({
    required String email,
    required String password,
    bool remember = false,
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

    final bodyData = response.body['data'];
    final bodyToken = bodyData is Map<String, dynamic>
        ? VendorApiTransport.safeStringField(bodyData, 'token')
        : null;
    final token =
        response.cookies[VendorAuthRemoteDataSource.dashboardTokenCookie] ??
        bodyToken;

    if (token == null || token.isEmpty) {
      throw VendorAuthException.server();
    }

    await _localStorage.storeDashboardSession(
      token: token,
      actorType: _vendorActorType,
    );

    return VendorSessionMapper.fromPayload(
      response.body,
      token: token,
      actorType: _vendorActorType,
    );
  }

  @override
  Future<VendorSession?> restoreSession() async {
    final token = await _localStorage.getClientToken();
    final actorType = await _localStorage.getDashboardActorType();

    if (token == null || token.isEmpty || actorType != _vendorActorType) {
      await clearSession();
      return null;
    }

    final response = await _remote.fetchProfile(token);

    if (response.statusCode == 401 || response.statusCode == 423) {
      await clearSession();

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

    return VendorSessionMapper.fromPayload(
      response.body,
      token: token,
      actorType: _vendorActorType,
    );
  }

  @override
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

    final data = response.body['data'];
    final resetToken = data is Map<String, dynamic>
        ? data['reset_token']
        : null;

    if (resetToken is! String || resetToken.isEmpty) {
      throw VendorAuthException.server();
    }

    return resetToken;
  }

  @override
  Future<void> changePassword({
    required String password,
    String? email,
    String? resetToken,
  }) async {
    final isPasswordResetFlow =
        email != null &&
        email.trim().isNotEmpty &&
        resetToken != null &&
        resetToken.trim().isNotEmpty;

    late final VendorApiResponse response;

    if (isPasswordResetFlow) {
      response = await _remote.resetPassword(
        email: email,
        resetToken: resetToken,
        password: password,
      );
    } else {
      final token = await _localStorage.getClientToken();

      if (token == null || token.isEmpty) {
        throw VendorAuthException.invalidCredentials();
      }

      response = await _remote.changePassword(token: token, password: password);
    }

    if (!response.isSuccess) {
      if (!isPasswordResetFlow && response.statusCode == 401) {
        await _expireSession();
      }

      VendorAuthErrorMapper.throwFromResponse(
        response.statusCode,
        response.body,
      );
    }

    if (isPasswordResetFlow) {
      return;
    }

    final newToken =
        response.cookies[VendorAuthRemoteDataSource.dashboardTokenCookie];

    if (newToken == null || newToken.isEmpty) {
      throw VendorAuthException.server();
    }

    await _localStorage.storeDashboardSession(
      token: newToken,
      actorType: _vendorActorType,
    );
  }

  @override
  Future<void> requestPasswordResetOtp({required String email}) async {
    final response = await _remote.requestPasswordResetOtp(email);

    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(
        response.statusCode,
        response.body,
      );
    }

    if (!_hasRecognizedSuccessPayload(response.body)) {
      throw VendorAuthException.server();
    }
  }

  @override
  Future<VendorSession> fetchProfileDetails({String? lang}) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw VendorAuthException.invalidCredentials();
    }

    final response = await _remote.fetchProfile(token, lang: lang);

    if (response.statusCode == 401) {
      await _expireSession();
    }

    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(
        response.statusCode,
        response.body,
      );
    }

    return VendorSessionMapper.fromPayload(
      response.body,
      token: token,
      actorType: _vendorActorType,
    );
  }

  @override
  Future<VendorSession> updateProfile({
    required String name,
    required String nameLocale,
    String? phone,
    String? lang,
  }) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw VendorAuthException.invalidCredentials();
    }

    final response = await _remote.updateProfile(
      token: token,
      name: name,
      nameLocale: nameLocale,
      phone: phone,
      lang: lang,
    );

    if (response.statusCode == 401) {
      await _expireSession();
    }

    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(
        response.statusCode,
        response.body,
      );
    }

    return VendorSessionMapper.fromPayload(
      response.body,
      token: token,
      actorType: _vendorActorType,
    );
  }

  @override
  Future<VendorSession> uploadLogo({
    required String imagePath,
    String? lang,
  }) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw VendorAuthException.invalidCredentials();
    }

    final response = await _remote.uploadLogo(
      token: token,
      imagePath: imagePath,
      lang: lang,
    );

    if (response.statusCode == 401) {
      await _expireSession();
    }

    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(
        response.statusCode,
        response.body,
      );
    }

    return VendorSessionMapper.fromPayload(
      response.body,
      token: token,
      actorType: _vendorActorType,
    );
  }

  @override
  Future<void> updateStoreStatus(bool isOpen) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw VendorAuthException.invalidCredentials();
    }

    final response = await _remote.updateStoreStatus(
      token: token,
      isOpen: isOpen,
    );

    if (response.statusCode == 401) {
      await _expireSession();
      throw VendorAuthException.invalidCredentials();
    }

    if (!response.isSuccess) {
      _throwUpdateStoreStatusFailure(response);
    }
  }

  @override
  Future<void> logout() async {
    final token = await _localStorage.getClientToken();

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
            'VendorAuthRepository.logout: remote revocation failed, '
            'proceeding with local logout',
      );
    } finally {
      await clearSession();
    }
  }

  Future<void> clearSession() async {
    await _localStorage.deleteDashboardSession();
  }

  Future<void> _expireSession() async {
    final onSessionExpired = _onSessionExpired;
    if (onSessionExpired != null) {
      await onSessionExpired();
      return;
    }
    await clearSession();
    SessionExpiryBus.notifyExpired();
  }

  Never _throwUpdateStoreStatusFailure(VendorApiResponse response) {
    final message = VendorApiTransport.safeStringField(
      response.body,
      'message',
    );
    switch (response.statusCode) {
      case 422:
        throw VendorAuthException.validation(message);
      case 423:
        throw VendorAuthException.suspended(message);
      case 429:
        throw VendorAuthException.rateLimited(message);
      default:
        throw VendorAuthException.server(message);
    }
  }

  bool _hasRecognizedSuccessPayload(Map<String, dynamic> body) {
    if (body.isEmpty) {
      return false;
    }

    final message = VendorApiTransport.safeStringField(body, 'message');
    if (message != null && message.trim().isNotEmpty) {
      return true;
    }

    if (body['success'] is bool) {
      return true;
    }

    final data = body['data'];
    return data is Map<String, dynamic> && data.isNotEmpty;
  }

  void dispose() {
    _remote.dispose();
  }
}
