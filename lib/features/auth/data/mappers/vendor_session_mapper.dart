import '../../domain/exceptions/vendor_auth_exception.dart';
import '../../domain/entities/vendor_session.dart';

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
      storeNameTranslations: _storeNameTranslations(vendor),
      logoUrl: _logoUrl(vendor),
      ownerName: _ownerName(vendor),
      phone: _phone(vendor),
      cityName: _cityName(vendor),
    );
  }

  static Map<String, dynamic> _vendorData(Map<String, dynamic> payload) {
    final data = payload['data'] is Map<String, dynamic>
        ? payload['data'] as Map<String, dynamic>
        : null;

    if (data == null) {
      throw VendorAuthException.server();
    }

    final vendor = data['vendor'];
    if (vendor is! Map<String, dynamic>) {
      throw VendorAuthException.server();
    }

    return vendor;
  }

  static int _vendorId(Map<String, dynamic> vendor) {
    final rawId = vendor['id'];
    if (rawId is int) {
      return rawId;
    }

    final parsed = int.tryParse('$rawId');
    if (parsed == null) {
      // A missing/unparsable vendor id means the backend response is
      // malformed — silently falling back to `0` would be indistinguishable
      // from a real vendor id downstream (e.g. accidentally matching
      // another vendor's data). Fail loudly instead.
      throw VendorAuthException.server();
    }

    return parsed;
  }

  static String _vendorEmail(Map<String, dynamic> vendor) {
    final email = vendor['email'];
    if (email is String && email.isNotEmpty) {
      return email;
    }
    throw VendorAuthException.server();
  }

  static Map<String, String>? _storeNameTranslations(
    Map<String, dynamic> vendor,
  ) {
    final translations = vendor['name_translations'];
    if (translations is Map) {
      final resolved = <String, String>{};
      translations.forEach((key, value) {
        if (value is String && value.isNotEmpty) {
          resolved['$key'] = value;
        }
      });
      if (resolved.isNotEmpty) {
        return resolved;
      }
    }

    final name = vendor['name'];
    if (name is String && name.isNotEmpty) {
      return {'en': name};
    }

    return null;
  }

  static String? _logoUrl(Map<String, dynamic> vendor) {
    final profileImg = vendor['profile_img_url'];
    if (profileImg is Map<String, dynamic>) {
      final url = profileImg['download_url'];
      return url is String && url.isNotEmpty ? url : null;
    }
    return null;
  }

  static String? _phone(Map<String, dynamic> vendor) {
    final phone = vendor['phone'];
    return phone is String && phone.isNotEmpty ? phone : null;
  }

  static String? _cityName(Map<String, dynamic> vendor) {
    final city = vendor['city'];
    if (city is Map<String, dynamic>) {
      final name = city['name'];
      return name is String && name.isNotEmpty ? name : null;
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
