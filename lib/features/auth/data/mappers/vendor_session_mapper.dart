import '../models/vendor_session.dart';

/// Builds a [VendorSession] from the `data.vendor` object returned by the
/// login / profile endpoints. The token and actor type come from the caller
/// (cookie / local storage) rather than the payload.
abstract final class VendorSessionMapper {
  static VendorSession fromPayload(
    Map<String, dynamic> payload, {
    required String token,
    required String actorType,
  }) {
    final vendor = _vendorData(payload);

    return VendorSession(
      token: token,
      actorType: actorType,
      vendorId: _vendorId(vendor),
      email: _vendorEmail(vendor),
      mustChangePassword: vendor['must_change_password'] == true,
      isOpen: vendor['is_open'] == true,
      storeName: _storeName(vendor),
      logoUrl: _logoUrl(vendor),
      ownerName: _ownerName(vendor),
    );
  }

  static Map<String, dynamic> _vendorData(Map<String, dynamic> payload) {
    final data = payload['data'] is Map<String, dynamic>
        ? payload['data'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return data['vendor'] is Map<String, dynamic>
        ? data['vendor'] as Map<String, dynamic>
        : const <String, dynamic>{};
  }

  static int _vendorId(Map<String, dynamic> vendor) {
    final rawId = vendor['id'];
    if (rawId is int) {
      return rawId;
    }
    return int.tryParse('$rawId') ?? 0;
  }

  static String _vendorEmail(Map<String, dynamic> vendor, {String fallback = ''}) {
    final email = vendor['email'];
    return email is String && email.isNotEmpty ? email : fallback;
  }

  static String? _storeName(Map<String, dynamic> vendor) {
    final name = vendor['name'];
    return name is String && name.isNotEmpty ? name : null;
  }

  static String? _logoUrl(Map<String, dynamic> vendor) {
    final profileImg = vendor['profile_img_url'];
    if (profileImg is Map<String, dynamic>) {
      final url = profileImg['download_url'];
      return url is String && url.isNotEmpty ? url : null;
    }
    return null;
  }

  static String? _ownerName(Map<String, dynamic> vendor) {
    final registration = vendor['registration'];
    if (registration is Map<String, dynamic>) {
      final owners = registration['owners'];
      if (owners is List && owners.isNotEmpty) {
        final firstOwner = owners.first;
        if (firstOwner is Map<String, dynamic>) {
          final fullName = firstOwner['full_name'];
          return fullName is String && fullName.isNotEmpty ? fullName : null;
        }
      }
    }
    return null;
  }
}
