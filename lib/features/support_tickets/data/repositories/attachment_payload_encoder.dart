import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;

import '../../domain/models/pending_attachment.dart';

/// Base64-encodes every pending attachment into the inline
/// `{file_data, file_name}` shape `StoreVendorSupportTicketRequest` expects.
///
/// Run via [compute] (a fresh isolate) rather than inline: with up to 5
/// full-size images, `base64Encode` alone can take long enough to visibly
/// jank the UI thread right when the vendor taps send — moving it off the
/// isolate keeps the app responsive while the encoding happens.
Future<List<Map<String, String>>> encodeAttachmentPayloads(
  List<PendingAttachment> attachments,
) {
  if (attachments.isEmpty) {
    return Future.value(const []);
  }

  return compute(_encode, attachments);
}

List<Map<String, String>> _encode(List<PendingAttachment> attachments) {
  return [
    for (final attachment in attachments)
      {
        'file_data':
            'data:${attachment.mimeType};base64,'
            '${base64Encode(attachment.bytes)}',
        'file_name': attachment.fileName,
      },
  ];
}
