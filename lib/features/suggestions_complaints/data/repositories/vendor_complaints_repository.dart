import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';

import '../../../auth/data/contracts/vendor_session_store.dart';
import '../../domain/exceptions/vendor_complaints_exception.dart';
import '../datasources/vendor_complaints_remote_data_source.dart';

class VendorComplaintsRepository {
  VendorComplaintsRepository({
    VendorComplaintsRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
  }) : _remote =
           remoteDataSource ?? VendorComplaintsRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService();

  final VendorComplaintsRemoteDataSource _remote;
  final VendorSessionStore _localStorage;

  String? _primaryErrorMessage(Map<String, dynamic> body) {
    final errors = body['errors'];
    if (errors is! Map) {
      return body['message'] as String?;
    }

    for (final value in errors.values) {
      if (value is List && value.isNotEmpty && value.first is String) {
        return value.first as String;
      }

      if (value is String && value.trim().isNotEmpty) {
        return value;
      }
    }

    return body['message'] as String?;
  }

  Future<void> submit({
    required String name,
    required String phone,
    required String email,
    required String type,
    required String message,
  }) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw const VendorComplaintsException();
    }

    final response = await _remote.submit(
      token: token,
      payload: {
        'name': name.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'type': type.trim(),
        'message': message.trim(),
      },
    );

    if (response.statusCode == 401) {
      SessionExpiryBus.notifyExpired();
      throw const VendorComplaintsException();
    }

    if (!response.isSuccess) {
      throw VendorComplaintsException(
        _primaryErrorMessage(response.body),
        response.statusCode,
      );
    }
  }

  void dispose() => _remote.dispose();
}
