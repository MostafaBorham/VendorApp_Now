import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result_async.dart';

import '../../application/support_tickets_providers.dart';
import '../../application/support_tickets_queries.dart';

/// Fetches an attachment's raw bytes through the authenticated repository
/// call, keyed by its `download_url` so every bubble referencing the same
/// attachment shares one in-flight request/result.
final attachmentBytesProvider = FutureProvider.autoDispose
    .family<Uint8List, String>((ref, downloadUrl) async {
      final result = await ref
          .read(downloadSupportTicketAttachmentUseCaseProvider)
          .call(DownloadSupportTicketAttachmentQuery(downloadUrl));
      final bytes = await result.asFuture();
      return Uint8List.fromList(bytes);
    });
