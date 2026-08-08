import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show compute;

import '../../domain/entities/pending_attachment.dart';

Future<List<Map<String, String>>> encodeAttachmentPayloads(
  List<PendingAttachment> attachments,
) {
  if (attachments.isEmpty) {
    return Future.value(const []);
  }

  return compute(_encode, attachments);
}

List<Map<String, String>> _encode(List<PendingAttachment> attachments) {
  return attachments.map(_encodeOne).toList(growable: false);
}

Map<String, String> _encodeOne(PendingAttachment attachment) {
  final bytes = attachment.bytes;
  final encodedBytes = bytes ?? _readBytesFromFile(attachment.filePath);
  return {
    'file_data':
        'data:${attachment.mimeType};base64,${base64Encode(encodedBytes)}',
    'file_name': attachment.fileName,
  };
}

List<int> _readBytesFromFile(String? filePath) {
  if (filePath == null || filePath.trim().isEmpty) {
    throw StateError('PendingAttachment requires bytes or a valid filePath.');
  }

  return File(filePath).readAsBytesSync();
}
