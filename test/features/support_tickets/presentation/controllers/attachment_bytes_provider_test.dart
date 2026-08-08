import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/di/session_providers.dart';
import 'package:nowdelivery_vendor_app/core/session/session_cleanup_service.dart';
import 'package:nowdelivery_vendor_app/core/session/session_cleanup_task.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/application/support_tickets_providers.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/repositories/vendor_support_tickets_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/pending_attachment.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket_thread.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_tickets_page.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/controllers/attachment_bytes_provider.dart';

class _CountingRepository extends VendorSupportTicketsRepositoryImpl {
  int downloadCallCount = 0;

  @override
  Future<List<int>> downloadAttachmentBytes(String url) async {
    downloadCallCount++;
    return Uint8List.fromList([1, 2, 3]);
  }

  @override
  Future<SupportTicketThread> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List<PendingAttachment> attachments = const [],
    String? idempotencyKey,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<SupportTicketThread> reply({
    required int ticketId,
    required String body,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<SupportTicketThread> showTicket(int ticketId) async {
    throw UnimplementedError();
  }

  @override
  void dispose() {}
}

class _AttachmentBytesCleanupTask implements SessionCleanupTask {
  const _AttachmentBytesCleanupTask(this._cache);

  final AttachmentBytesCache _cache;

  @override
  String get debugLabel => 'AttachmentBytesCache.clear';

  @override
  Future<void> clear() async {
    _cache.clear();
  }
}

void main() {
  test(
    'evicts older cached entries when the byte budget is exceeded',
    () async {
      final cache = AttachmentBytesCache(maxEntries: 10, maxBytes: 5);
      var aLoads = 0;
      var bLoads = 0;

      await cache.load('a', () async {
        aLoads++;
        return Uint8List.fromList([1, 2, 3]);
      });

      await cache.load('b', () async {
        bLoads++;
        return Uint8List.fromList([4, 5, 6]);
      });

      await cache.load('a', () async {
        aLoads++;
        return Uint8List.fromList([1, 2, 3]);
      });

      expect(aLoads, 2);
      expect(bLoads, 1);
    },
  );

  test('does not cache an attachment larger than the byte budget', () async {
    final cache = AttachmentBytesCache(maxEntries: 10, maxBytes: 5);
    var loads = 0;

    Future<Uint8List> loadLarge() async {
      loads++;
      return Uint8List.fromList([1, 2, 3, 4, 5, 6]);
    }

    await cache.load('large', loadLarge);
    await cache.load('large', loadLarge);

    expect(loads, 2);
  });

  test(
    'attachment bytes stay cached across provider invalidation for the same url',
    () async {
      final repository = _CountingRepository();
      final container = ProviderContainer(
        overrides: [
          vendorSupportTicketsRepositoryProvider.overrideWith(
            (ref) => repository,
          ),
        ],
      );
      addTearDown(container.dispose);

      final first = await container.read(
        attachmentBytesProvider('https://cdn.example.com/a.png').future,
      );

      container.invalidate(
        attachmentBytesProvider('https://cdn.example.com/a.png'),
      );

      final second = await container.read(
        attachmentBytesProvider('https://cdn.example.com/a.png').future,
      );

      expect(first, [1, 2, 3]);
      expect(second, [1, 2, 3]);
      expect(repository.downloadCallCount, 1);
    },
  );

  test('session cleanup clears cached attachment bytes', () async {
    final repository = _CountingRepository();
    final container = ProviderContainer(
      overrides: [
        vendorSupportTicketsRepositoryProvider.overrideWith(
          (ref) => repository,
        ),
        sessionCleanupServiceProvider.overrideWith(
          (ref) => SessionCleanupService(
            cleanupTasks: [
              _AttachmentBytesCleanupTask(
                ref.read(attachmentBytesCacheProvider),
              ),
            ],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(
      attachmentBytesProvider('https://cdn.example.com/a.png').future,
    );
    await container.read(sessionCleanupServiceProvider).clear();
    container.invalidate(
      attachmentBytesProvider('https://cdn.example.com/a.png'),
    );
    await container.read(
      attachmentBytesProvider('https://cdn.example.com/a.png').future,
    );

    expect(repository.downloadCallCount, 2);
  });
}
