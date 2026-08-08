import 'dart:typed_data';
import 'dart:collection';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result_async.dart';

import '../../application/support_tickets_providers.dart';
import '../../domain/usecases/support_tickets_queries.dart';

class AttachmentBytesCache {
  AttachmentBytesCache({
    this.maxEntries = 24,
    this.maxBytes = 24 * 1024 * 1024,
  });

  final int maxEntries;
  final int maxBytes;
  final LinkedHashMap<String, Future<Uint8List>> _entries = LinkedHashMap();
  final Map<String, int> _entrySizes = <String, int>{};
  int _cachedBytes = 0;

  Future<Uint8List> load(
    String downloadUrl,
    Future<Uint8List> Function() loader,
  ) {
    final cached = _entries.remove(downloadUrl);
    if (cached != null) {
      _entries[downloadUrl] = cached;
      return cached;
    }

    late final Future<Uint8List> future;
    future = loader()
        .then(
          (bytes) => bytes,
          onError: (Object error, StackTrace stackTrace) {
            _remove(downloadUrl);
            throw error;
          },
        )
        .then((bytes) {
          if (!identical(_entries[downloadUrl], future)) {
            return bytes;
          }

          final sizeInBytes = bytes.lengthInBytes;
          if (sizeInBytes > maxBytes) {
            _remove(downloadUrl);
            return bytes;
          }

          final previousSize = _entrySizes[downloadUrl];
          if (previousSize != null) {
            _cachedBytes -= previousSize;
          }
          _entrySizes[downloadUrl] = sizeInBytes;
          _cachedBytes += sizeInBytes;
          _trimToCapacity(preserveKey: downloadUrl);
          return bytes;
        });
    _entries[downloadUrl] = future;
    _trimToCapacity(preserveKey: downloadUrl);
    return future;
  }

  void clear() {
    _entries.clear();
    _entrySizes.clear();
    _cachedBytes = 0;
  }

  void _trimToCapacity({String? preserveKey}) {
    while (_entries.length > maxEntries) {
      final candidate = _oldestKey(excluding: preserveKey);
      if (candidate == null) {
        break;
      }
      _remove(candidate);
    }

    while (_cachedBytes > maxBytes) {
      final candidate = _oldestSizedKey(excluding: preserveKey);
      if (candidate == null) {
        break;
      }
      _remove(candidate);
    }
  }

  String? _oldestKey({String? excluding}) {
    for (final key in _entries.keys) {
      if (key != excluding) {
        return key;
      }
    }
    return null;
  }

  String? _oldestSizedKey({String? excluding}) {
    for (final key in _entries.keys) {
      if (key == excluding) {
        continue;
      }
      if (_entrySizes.containsKey(key)) {
        return key;
      }
    }
    return null;
  }

  void _remove(String key) {
    _entries.remove(key);
    final previousSize = _entrySizes.remove(key);
    if (previousSize != null) {
      _cachedBytes -= previousSize;
    }
  }
}

final attachmentBytesCacheProvider = Provider<AttachmentBytesCache>((ref) {
  final cache = AttachmentBytesCache();
  ref.onDispose(cache.clear);
  return cache;
});

/// Fetches an attachment's raw bytes through the authenticated repository
/// call, keyed by its `download_url` so every bubble referencing the same
/// attachment shares one in-flight request/result.
final attachmentBytesProvider = FutureProvider.autoDispose
    .family<Uint8List, String>((ref, downloadUrl) async {
      return ref.read(attachmentBytesCacheProvider).load(downloadUrl, () async {
        final result = await ref
            .read(downloadSupportTicketAttachmentUseCaseProvider)
            .call(DownloadSupportTicketAttachmentQuery(downloadUrl));
        final bytes = await result.asFuture();
        return Uint8List.fromList(bytes);
      });
    });
