import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';
import 'package:nowdelivery_vendor_app/core/session/session_expiry_handler.dart';
import 'package:nowdelivery_vendor_app/core/session/vendor_session_guard.dart';

import '../../../auth/domain/repositories/vendor_session_store.dart';
import '../../domain/repositories/vendor_complaints_repository.dart';
import '../../domain/exceptions/vendor_complaints_exception.dart';
import '../../domain/entities/vendor_complaints_page.dart';
import '../datasources/vendor_complaints_remote_data_source.dart';
import '../mappers/vendor_complaint_payload_mapper.dart';

class VendorComplaintsRepositoryImpl implements VendorComplaintsRepository {
  VendorComplaintsRepositoryImpl({
    VendorComplaintsRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
    this._onSessionExpired,
  }) : _remote =
           remoteDataSource ?? VendorComplaintsRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService();

  static const int defaultPerPage = 20;

  final VendorComplaintsRemoteDataSource _remote;
  final VendorSessionStore _localStorage;
  final SessionExpiryHandler? _onSessionExpired;
  VendorSessionGuard get _sessionGuard => VendorSessionGuard(
    sessionStore: _localStorage,
    onSessionExpired: _onSessionExpired,
  );

  @override
  Future<VendorComplaintsPage> fetchMySubmissionsPage({
    required int page,
    int perPage = defaultPerPage,
  }) async {
    final token = await _sessionGuard.requireToken(
      const VendorComplaintsException(),
    );

    final response = await _remote.fetchMySubmissions(
      token: token,
      page: page,
      perPage: perPage,
    );

    if (response.statusCode == 401) {
      await _sessionGuard.notifySessionExpired();
      throw const VendorComplaintsException();
    }

    if (!response.isSuccess) {
      throw VendorComplaintsException(
        _primaryErrorMessage(response.body),
        response.statusCode,
      );
    }

    final data = response.body['data'];
    if (data is! Map<String, dynamic>) {
      throw const VendorComplaintsException(
        'Invalid complaints response.',
        500,
      );
    }

    final rawSubmissions = data['complaints'];
    if (rawSubmissions is! List) {
      throw const VendorComplaintsException(
        'Invalid complaints response.',
        500,
      );
    }
    final submissions = rawSubmissions
        .map<Map<String, dynamic>>((submission) {
          if (submission is! Map<String, dynamic>) {
            throw const VendorComplaintsException(
              'Invalid complaints response.',
              500,
            );
          }
          return submission;
        })
        .map(VendorComplaintPayloadMapper.fromMap)
        .toList();

    final pagination = data['pagination'];
    if (pagination is! Map<String, dynamic>) {
      throw const VendorComplaintsException(
        'Invalid complaints response.',
        500,
      );
    }
    final hasMore = pagination['has_more'] == true;

    return VendorComplaintsPage(submissions: submissions, hasMore: hasMore);
  }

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

  @override
  Future<void> submit({
    required String name,
    required String phone,
    required String email,
    required String type,
    required String message,
  }) async {
    final token = await _sessionGuard.requireToken(
      const VendorComplaintsException(),
    );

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
      await _sessionGuard.notifySessionExpired();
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
