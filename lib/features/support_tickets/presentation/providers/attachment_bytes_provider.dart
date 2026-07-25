import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'support_tickets_provider.dart';

/// Fetches an attachment's raw bytes through the authenticated repository
/// call, keyed by its `download_url` so every bubble referencing the same
/// attachment shares one in-flight request/result.
final attachmentBytesProvider = FutureProvider.autoDispose
    .family<Uint8List, String>((ref, downloadUrl) async {
      final bytes = await ref
          .read(vendorSupportTicketsRepositoryProvider)
          .downloadAttachmentBytes(downloadUrl);
      return Uint8List.fromList(bytes);
    });
