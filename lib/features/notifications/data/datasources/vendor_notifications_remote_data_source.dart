import 'package:nowdelivery_vendor_app/core/network/backend_api_config.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_response.dart';
import 'package:nowdelivery_vendor_app/core/network/vendor_api_transport.dart';

import '../../domain/entities/vendor_notification.dart';
import '../../domain/exceptions/vendor_notifications_exception.dart';

class VendorNotificationsRemoteDataSource extends VendorApiTransport {
  VendorNotificationsRemoteDataSource({super.client});

  static const int maxPerPage = 50;

  Future<VendorApiResponse> fetchNotifications({
    required String token,
    required int page,
    int perPage = maxPerPage,
    String? category,
    bool? unreadOnly,
    String? status,
  }) async {
    final uri = BackendApiConfig.buildUri('/api/v1/notifications').replace(
      queryParameters: {
        'page': '$page',
        'per_page': '$perPage',
        if (category != null && category.isNotEmpty) 'category': category,
        if (unreadOnly != null) 'unread_only': unreadOnly ? '1' : '0',
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorNotificationsException.transportFailure(message),
      retries: 2,
    );

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorApiResponse> fetchUnreadCount({required String token}) async {
    final uri = BackendApiConfig.buildUri('/api/v1/notifications/unread-count');

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorNotificationsException.transportFailure(message),
      retries: 2,
    );

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorApiResponse> markAsRead({
    required String token,
    required String notificationId,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/notifications/${Uri.encodeComponent(notificationId)}/read',
    );

    final response = await send(
      () => client.post(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorNotificationsException.transportFailure(message),
    );

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorApiResponse> markAllAsRead({required String token}) async {
    final uri = BackendApiConfig.buildUri('/api/v1/notifications/read-all');

    final response = await send(
      () => client.post(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorNotificationsException.transportFailure(message),
    );

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorApiResponse> deleteNotification({
    required String token,
    required String notificationId,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/notifications/${Uri.encodeComponent(notificationId)}',
    );

    final response = await send(
      () => client.delete(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorNotificationsException.transportFailure(message),
    );

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorApiResponse> registerDeviceToken({
    required String token,
    required String deviceToken,
    String? platform,
    String? deviceName,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/notifications/device-tokens',
    );

    final body = <String, dynamic>{'token': deviceToken};
    if (platform != null && platform.isNotEmpty) {
      body['platform'] = platform;
    }
    if (deviceName != null && deviceName.isNotEmpty) {
      body['device_name'] = deviceName;
    }

    final response = await send(
      () => client.post(uri, headers: buildHeaders(token), body: body),
      onTransportFailure: (message) =>
          throw VendorNotificationsException.transportFailure(message),
    );

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorApiResponse> unregisterDeviceToken({
    required String token,
    required String deviceToken,
  }) async {
    final uri = BackendApiConfig.buildUri(
      '/api/v1/notifications/device-tokens',
    );

    final response = await send(
      () => client.delete(
        uri,
        headers: buildHeaders(token),
        body: {'token': deviceToken},
      ),
      onTransportFailure: (message) =>
          throw VendorNotificationsException.transportFailure(message),
    );

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorApiResponse> fetchPreferences({required String token}) async {
    final uri = BackendApiConfig.buildUri('/api/v1/notifications/preferences');

    final response = await send(
      () => client.get(uri, headers: buildHeaders(token)),
      onTransportFailure: (message) =>
          throw VendorNotificationsException.transportFailure(message),
      retries: 2,
    );

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }

  Future<VendorApiResponse> updatePreferences({
    required String token,
    required List<NotificationPreferenceUpdate> updates,
  }) async {
    final uri = BackendApiConfig.buildUri('/api/v1/notifications/preferences');
    final payload = <Map<String, dynamic>>[];
    for (final u in updates) {
      final row = <String, dynamic>{
        'type': u.type,
        'channel': u.channel,
        'enabled': u.enabled,
      };
      if (u.category.isNotEmpty) {
        row['category'] = u.category;
      }
      payload.add(row);
    }

    final response = await send(
      () => client.put(
        uri,
        headers: buildHeaders(token),
        body: {'preferences': payload},
      ),
      onTransportFailure: (message) =>
          throw VendorNotificationsException.transportFailure(message),
    );

    return VendorApiResponse(
      statusCode: response.statusCode,
      body: decodeBody(response.body),
    );
  }
}
