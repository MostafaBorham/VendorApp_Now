import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/application_information.dart';
import '../mappers/application_information_payload_mapper.dart';

class ApplicationInformationCacheDataSource {
  ApplicationInformationCacheDataSource({SharedPreferences? preferences})
    : _preferencesFuture = preferences == null
          ? SharedPreferences.getInstance()
          : Future<SharedPreferences>.value(preferences);

  static const String _vendorLegalContentCacheKey =
      'vendor_legal_content_cache';

  final Future<SharedPreferences> _preferencesFuture;

  Future<ApplicationInformation?> read() async {
    final preferences = await _preferencesFuture;
    final raw = preferences.getString(_vendorLegalContentCacheKey);
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }

      return ApplicationInformationPayloadMapper.fromMap(decoded);
    } on FormatException {
      return null;
    }
  }

  Future<void> write(ApplicationInformation content) async {
    final preferences = await _preferencesFuture;
    await preferences.setString(
      _vendorLegalContentCacheKey,
      jsonEncode(ApplicationInformationPayloadMapper.toMap(content)),
    );
  }
}
