import 'package:nowdelivery_vendor_app/core/network/vendor_api_response.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/datasources/vendor_auth_remote_data_source.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/mappers/vendor_session_mapper.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/entities/vendor_session.dart';

class AuthRepositoryResponseParser {
  const AuthRepositoryResponseParser({required this.actorType});

  final String actorType;

  String extractLoginToken(VendorApiResponse response) {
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

    return token;
  }

  String extractResetToken(VendorApiResponse response) {
    final data = response.body['data'];
    final resetToken = data is Map<String, dynamic>
        ? data['reset_token']
        : null;

    if (resetToken is! String || resetToken.isEmpty) {
      throw VendorAuthException.server();
    }

    return resetToken;
  }

  VendorSession mapSession({
    required Map<String, dynamic> payload,
    required String token,
  }) {
    return VendorSessionMapper.fromPayload(
      payload,
      token: token,
      actorType: actorType,
    );
  }

  bool hasRecognizedSuccessPayload(Map<String, dynamic> body) {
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

  Never throwUpdateStoreStatusFailure(VendorApiResponse response) {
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
}
