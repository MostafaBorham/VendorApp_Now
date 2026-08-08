import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/legal_document_content.dart';
import '../mappers/legal_document_content_payload_mapper.dart';

class LegalContentCacheDataSource {
  LegalContentCacheDataSource({SharedPreferences? preferences})
    : _preferencesFuture = preferences == null
          ? SharedPreferences.getInstance()
          : Future<SharedPreferences>.value(preferences);

  static const String _vendorLegalContentCacheKey =
      'vendor_legal_content_cache';

  final Future<SharedPreferences> _preferencesFuture;

  Future<LegalDocumentContent?> read() async {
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

      return LegalDocumentContentPayloadMapper.fromMap(decoded);
    } on FormatException {
      return null;
    }
  }

  Future<void> write(LegalDocumentContent content) async {
    final preferences = await _preferencesFuture;
    await preferences.setString(
      _vendorLegalContentCacheKey,
      jsonEncode(LegalDocumentContentPayloadMapper.toMap(content)),
    );
  }
}
