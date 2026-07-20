import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';
import 'package:nowdelivery_vendor_app/features/products/data/repositories/vendor_products_repository.dart';

import '../contracts/vendor_session_store.dart';
import '../datasources/vendor_auth_remote_data_source.dart';
import '../mappers/vendor_session_mapper.dart';
import '../support/vendor_auth_error_mapper.dart';
import '../../domain/exceptions/vendor_auth_exception.dart';
import '../models/vendor_session.dart';

/// Orchestrates the vendor auth use cases: it drives the remote data source,
/// persists/clears the local session, maps payloads to [VendorSession] and
/// signals session expiry. All raw HTTP lives in [VendorAuthRemoteDataSource]
/// and all payload/error mapping in the dedicated mappers.
class VendorAuthRepository {
  VendorAuthRepository({
    VendorAuthRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
  }) : _remote =
           remoteDataSource ?? VendorAuthRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService();

  static const String _vendorActorType = 'vendor';

  final VendorAuthRemoteDataSource _remote;
  final VendorSessionStore _localStorage;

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
      VendorAuthErrorMapper.throwFromResponse(response.statusCode, response.body);
    }

    // `remember: false` logins (the only kind this app sends) don't get a
    // cookie from the backend — the token only comes back in the body.
    final bodyData = response.body['data'];
    final bodyToken = bodyData is Map<String, dynamic>
        ? bodyData['token'] as String?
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
        SessionExpiryBus.notifyExpired();
        return null;
      }
    }

    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(response.statusCode, response.body);
    }

    return VendorSessionMapper.fromPayload(
      response.body,
      token: token,
      actorType: _vendorActorType,
    );
  }

  /// Exchanges a one-time OTP code for a short-lived reset token. The reset
  /// endpoint requires this token (not the raw code) to change the password.
  Future<String> verifyPasswordResetOtp({
    required String email,
    required String code,
  }) async {
    final response = await _remote.verifyPasswordResetOtp(
      email: email,
      code: code,
    );

    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(response.statusCode, response.body);
    }

    final data = response.body['data'];
    final resetToken = data is Map<String, dynamic> ? data['reset_token'] : null;

    if (resetToken is! String || resetToken.isEmpty) {
      throw VendorAuthException.server();
    }

    return resetToken;
  }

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
        // The token authenticating this change was already dead — that's a
        // session expiry, not a validation error.
        SessionExpiryBus.notifyExpired();
      }

      VendorAuthErrorMapper.throwFromResponse(response.statusCode, response.body);
    }

    if (isPasswordResetFlow) {
      return;
    }

    // Changing the password revokes every existing token (including the one
    // used here), so the backend issues a fresh one via the dashboard cookie.
    final newToken = response.cookies[VendorAuthRemoteDataSource.dashboardTokenCookie];

    if (newToken == null || newToken.isEmpty) {
      throw VendorAuthException.server();
    }

    await _localStorage.storeDashboardSession(
      token: newToken,
      actorType: _vendorActorType,
    );
  }

  Future<void> requestPasswordResetOtp({required String email}) async {
    final response = await _remote.requestPasswordResetOtp(email);

    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(response.statusCode, response.body);
    }
  }

  /// Toggles the "Store Status" switch on the Orders screen. Throws
  /// [VendorAuthException] on failure — the caller is expected to revert its
  /// optimistic UI state and surface a message.
  ///
  /// Deliberately does not delegate non-401 failures to
  /// [VendorAuthErrorMapper]: that mapper's cases (must-change-password,
  /// suspended, vendor-only, invalid-OTP) are specific to the login/password
  /// flows it was built for and are meaningless for a store open/close
  /// toggle — mapping e.g. a 409 conflict here onto
  /// `VendorAuthException.mustChangePassword` would misreport what actually
  /// went wrong. Any non-401 failure is reported uniformly as
  /// [VendorAuthException.server], carrying the backend's own message
  /// through when it provided one.
  Future<void> updateStoreStatus(bool isOpen) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw VendorAuthException.invalidCredentials();
    }

    final response = await _remote.updateStoreStatus(token: token, isOpen: isOpen);

    if (response.statusCode == 401) {
      SessionExpiryBus.notifyExpired();
      throw VendorAuthException.server();
    }

    if (!response.isSuccess) {
      throw VendorAuthException.server(response.body['message'] as String?);
    }
  }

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
    } on VendorAuthException {
      // Local logout is authoritative for the app. Remote revocation is best-effort.
    } finally {
      await clearSession();
    }
  }

  Future<void> clearSession() async {
    await _localStorage.deleteDashboardSession();

    // The products screen caches the catalogue across navigations (see
    // VendorProductsRepository) — every path that ends a session, whether
    // an explicit logout or a 401-triggered expiry, funnels through here,
    // so this is the one place that must drop it. Otherwise a second
    // vendor signing in on the same device/app session could briefly see
    // the first vendor's cached products.
    VendorProductsRepository.invalidateCache();
  }

  void dispose() {
    _remote.dispose();
  }
}
