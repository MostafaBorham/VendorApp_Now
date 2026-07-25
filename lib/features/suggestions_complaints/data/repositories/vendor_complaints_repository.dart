import 'package:http/http.dart' as http;
import 'package:nowdelivery_vendor_app/core/network/session_expiry_bus.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';

import '../../../auth/data/contracts/vendor_session_store.dart';
import '../../domain/exceptions/vendor_complaints_exception.dart';
import '../datasources/vendor_complaints_remote_data_source.dart';
import '../models/vendor_complaint.dart';

/// One page of the vendor's own submitted complaints/suggestions — just
/// enough to drive infinite scroll: the page's own submissions, and whether
/// a further page exists.
class VendorComplaintsPage {
  const VendorComplaintsPage({required this.submissions, required this.hasMore});

  final List<VendorComplaint> submissions;
  final bool hasMore;
}

class VendorComplaintsRepository {
  VendorComplaintsRepository({
    VendorComplaintsRemoteDataSource? remoteDataSource,
    http.Client? client,
    VendorSessionStore? localStorage,
  }) : _remote =
           remoteDataSource ?? VendorComplaintsRemoteDataSource(client: client),
       _localStorage = localStorage ?? LocalStorageService();

  static const int defaultPerPage = 20;

  final VendorComplaintsRemoteDataSource _remote;
  final VendorSessionStore _localStorage;

  /// A single page of the vendor's own submission history, for the "My
  /// Submissions" screen's infinite scroll — not aggregated up front like
  /// [submit] is a one-shot action, since this history only ever grows.
  Future<VendorComplaintsPage> fetchMySubmissionsPage({
    required int page,
    int perPage = defaultPerPage,
  }) async {
    final token = await _localStorage.getClientToken();

    if (token == null || token.isEmpty) {
      throw const VendorComplaintsException();
    }

    final response = await _remote.fetchMySubmissions(
      token: token,
      page: page,
      perPage: perPage,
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

    final data = response.body['data'];
    final rawSubmissions = data is Map<String, dynamic> ? data['complaints'] : null;
    final submissions = rawSubmissions is List
        ? rawSubmissions.whereType<Map<String, dynamic>>().map(VendorComplaint.fromJson).toList()
        : <VendorComplaint>[];

    final pagination = data is Map<String, dynamic> ? data['pagination'] : null;
    final hasMore = pagination is Map<String, dynamic> && pagination['has_more'] == true;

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
