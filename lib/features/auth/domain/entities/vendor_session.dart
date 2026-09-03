import 'package:nowdelivery_vendor_app/core/value_objects.dart';

class VendorSession {
  const VendorSession({
    required this.token,
    required this.actorType,
    required this.vendorId,
    required this.email,
    required this.mustChangePassword,
    this.isOpen = false,
    this.storeNameTranslations,
    this.logoUrl,
    this.ownerName,
    this.phone,
    this.cityName,
  });

  final String token;
  final String actorType;
  final int vendorId;
  final String email;
  final bool mustChangePassword;

  final bool isOpen;

  /// Raw `{languageCode: name}` pairs from the backend's `name_translations`.
  /// Resolve to a display string with `context.localizedName(...)`.
  final Map<String, String>? storeNameTranslations;
  final String? logoUrl;
  final String? ownerName;
  final String? phone;

  /// Already resolved to the request's `lang` header by the backend
  /// (`VendorResource::serializeCity`) — the app's locale-correct display
  /// name, not a raw `ar`/`en` pair to choose between client-side.
  final String? cityName;

  SessionToken get sessionToken => SessionToken.parse(token);
  VendorId get vendorIdentity => VendorId.parse(vendorId);
}
