import 'package:nowdelivery_vendor_app/features/auth/data/datasources/vendor_auth_remote_data_source.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/mappers/vendor_auth_error_mapper.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/entities/vendor_session.dart';

import 'auth_repository_response_parser.dart';
import 'auth_session_guard.dart';

class AuthProfileRepositoryService {
  const AuthProfileRepositoryService({
    required this._remote,
    required this._sessionGuard,
    required this._responseParser,
  });

  final VendorAuthRemoteDataSource _remote;
  final AuthSessionGuard _sessionGuard;
  final AuthRepositoryResponseParser _responseParser;

  Future<VendorSession> fetchProfileDetails({String? lang}) async {
    final token = await _sessionGuard.requireToken();
    final response = await _remote.fetchProfile(token, lang: lang);

    await _sessionGuard.expireIfUnauthorized(response.statusCode);
    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(
        response.statusCode,
        response.body,
      );
    }

    return _responseParser.mapSession(payload: response.body, token: token);
  }

  Future<VendorSession> updateProfile({
    required String name,
    required String nameLocale,
    String? phone,
    String? lang,
  }) async {
    final token = await _sessionGuard.requireToken();
    final response = await _remote.updateProfile(
      token: token,
      name: name,
      nameLocale: nameLocale,
      phone: phone,
      lang: lang,
    );

    await _sessionGuard.expireIfUnauthorized(response.statusCode);
    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(
        response.statusCode,
        response.body,
      );
    }

    return _responseParser.mapSession(payload: response.body, token: token);
  }

  Future<VendorSession> uploadLogo({
    required String imagePath,
    String? lang,
  }) async {
    final token = await _sessionGuard.requireToken();
    final response = await _remote.uploadLogo(
      token: token,
      imagePath: imagePath,
      lang: lang,
    );

    await _sessionGuard.expireIfUnauthorized(response.statusCode);
    if (!response.isSuccess) {
      VendorAuthErrorMapper.throwFromResponse(
        response.statusCode,
        response.body,
      );
    }

    return _responseParser.mapSession(payload: response.body, token: token);
  }
}
