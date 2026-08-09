import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';
import 'package:nowdelivery_vendor_app/core/session/session_expiry_handler.dart';

import '../datasources/vendor_auth_remote_data_source.dart';
import '../services/auth_password_recovery_repository_service.dart';
import '../services/auth_profile_repository_service.dart';
import '../services/auth_repository_response_parser.dart';
import '../services/auth_session_guard.dart';
import '../services/auth_session_repository_service.dart';
import '../../domain/repositories/vendor_auth_repository.dart';
import '../../domain/repositories/vendor_profile_repository.dart';
import '../../domain/repositories/vendor_session_store.dart';
import '../../domain/entities/vendor_session.dart';

class VendorAuthRepositoryImpl
    implements VendorAuthRepository, VendorProfileRepository {
  VendorAuthRepositoryImpl({
    VendorAuthRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
    SessionExpiryHandler? onSessionExpired,
  }) : this._(
         remote: remoteDataSource ?? VendorAuthRemoteDataSource(client: client),
         localStorage: localStorage ?? LocalStorageService(),
         onSessionExpired: onSessionExpired,
       );

  VendorAuthRepositoryImpl._({
    required this._remote,
    required this._localStorage,
    required this._onSessionExpired,
  });

  static const String _vendorActorType = 'vendor';

  final VendorAuthRemoteDataSource _remote;
  final VendorSessionStore _localStorage;
  final SessionExpiryHandler? _onSessionExpired;

  AuthSessionGuard get _sessionGuard => AuthSessionGuard(
    sessionStore: _localStorage,
    actorType: _vendorActorType,
    onSessionExpired: _onSessionExpired,
  );

  AuthRepositoryResponseParser get _responseParser =>
      const AuthRepositoryResponseParser(actorType: _vendorActorType);

  AuthSessionRepositoryService get _sessionService =>
      AuthSessionRepositoryService(
        remote: _remote,
        sessionGuard: _sessionGuard,
        responseParser: _responseParser,
      );

  AuthPasswordRecoveryRepositoryService get _passwordRecoveryService =>
      AuthPasswordRecoveryRepositoryService(
        remote: _remote,
        responseParser: _responseParser,
      );

  AuthProfileRepositoryService get _profileService =>
      AuthProfileRepositoryService(
        remote: _remote,
        sessionGuard: _sessionGuard,
        responseParser: _responseParser,
      );

  @override
  Future<VendorSession> login({
    required String email,
    required String password,
    bool remember = false,
  }) async {
    return _sessionService.login(
      email: email,
      password: password,
      remember: remember,
    );
  }

  @override
  Future<VendorSession?> restoreSession() async {
    return _sessionService.restoreSession();
  }

  @override
  Future<String> verifyPasswordResetOtp({
    required String email,
    required String code,
  }) async {
    return _passwordRecoveryService.verifyPasswordResetOtp(
      email: email,
      code: code,
    );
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

    if (isPasswordResetFlow) {
      await _passwordRecoveryService.resetPassword(
        email: email,
        resetToken: resetToken,
        password: password,
      );
      return;
    }

    await _sessionService.changeAuthenticatedPassword(password: password);
  }

  @override
  Future<void> requestPasswordResetOtp({required String email}) async {
    await _passwordRecoveryService.requestPasswordResetOtp(email: email);
  }

  @override
  Future<VendorSession> fetchProfileDetails({String? lang}) async {
    return _profileService.fetchProfileDetails(lang: lang);
  }

  @override
  Future<VendorSession> updateProfile({
    required String name,
    required String nameLocale,
    String? phone,
    String? lang,
  }) async {
    return _profileService.updateProfile(
      name: name,
      nameLocale: nameLocale,
      phone: phone,
      lang: lang,
    );
  }

  @override
  Future<VendorSession> uploadLogo({
    required String imagePath,
    String? lang,
  }) async {
    return _profileService.uploadLogo(imagePath: imagePath, lang: lang);
  }

  @override
  Future<void> updateStoreStatus(bool isOpen) async {
    await _sessionService.updateStoreStatus(isOpen);
  }

  @override
  Future<void> logout() async {
    await _sessionService.logout();
  }

  Future<void> clearSession() async {
    await _sessionGuard.clearSession();
  }

  void dispose() {
    _remote.dispose();
  }
}
