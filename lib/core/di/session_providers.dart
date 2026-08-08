import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';
import 'package:nowdelivery_vendor_app/core/session/app_session_coordinator.dart';
import 'package:nowdelivery_vendor_app/core/session/session_cleanup_service.dart';
import 'package:nowdelivery_vendor_app/core/session/session_cleanup_task.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/repositories/vendor_session_store.dart';
import 'package:nowdelivery_vendor_app/features/products/data/repositories/vendor_products_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/local/support_ticket_seen_store.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/controllers/attachment_bytes_provider.dart';

final sessionStoreProvider = Provider<VendorSessionStore>((ref) {
  return LocalStorageService();
});

final supportTicketSeenStoreProvider = Provider<SupportTicketSeenStore>((ref) {
  return const SupportTicketSeenStore();
});

final cacheManagerProvider = Provider<DefaultCacheManager>((ref) {
  return DefaultCacheManager();
});

final attachmentBytesCacheProviderForSession = Provider<AttachmentBytesCache>((
  ref,
) {
  return ref.watch(attachmentBytesCacheProvider);
});

final sessionCleanupTasksProvider = Provider<List<SessionCleanupTask>>((ref) {
  return [
    _DashboardSessionCleanupTask(ref.watch(sessionStoreProvider)),
    const _VendorProductsCacheCleanupTask(),
    _SupportTicketSeenStoreCleanupTask(
      ref.watch(supportTicketSeenStoreProvider),
    ),
    _AttachmentBytesCacheCleanupTask(
      ref.watch(attachmentBytesCacheProviderForSession),
    ),
    _CacheManagerCleanupTask(ref.watch(cacheManagerProvider)),
  ];
});

final sessionCleanupServiceProvider = Provider<SessionCleanupService>((ref) {
  return SessionCleanupService(
    cleanupTasks: ref.watch(sessionCleanupTasksProvider),
  );
});

final appSessionCoordinatorProvider = Provider<AppSessionCoordinator>((ref) {
  return AppSessionCoordinator(
    cleanupService: ref.watch(sessionCleanupServiceProvider),
  );
});

class _DashboardSessionCleanupTask implements SessionCleanupTask {
  const _DashboardSessionCleanupTask(this._sessionStore);

  final VendorSessionStore _sessionStore;

  @override
  String get debugLabel => 'VendorSessionStore.deleteDashboardSession';

  @override
  Future<void> clear() {
    return _sessionStore.deleteDashboardSession();
  }
}

class _VendorProductsCacheCleanupTask implements SessionCleanupTask {
  const _VendorProductsCacheCleanupTask();

  @override
  String get debugLabel => 'VendorProductsRepositoryImpl.invalidateCache';

  @override
  Future<void> clear() async {
    VendorProductsRepositoryImpl.invalidateCache();
  }
}

class _SupportTicketSeenStoreCleanupTask implements SessionCleanupTask {
  const _SupportTicketSeenStoreCleanupTask(this._store);

  final SupportTicketSeenStore _store;

  @override
  String get debugLabel => 'SupportTicketSeenStore.clearAll';

  @override
  Future<void> clear() {
    return _store.clearAll();
  }
}

class _CacheManagerCleanupTask implements SessionCleanupTask {
  const _CacheManagerCleanupTask(this._cacheManager);

  final DefaultCacheManager _cacheManager;

  @override
  String get debugLabel => 'DefaultCacheManager.emptyCache';

  @override
  Future<void> clear() {
    return _cacheManager.emptyCache();
  }
}

class _AttachmentBytesCacheCleanupTask implements SessionCleanupTask {
  const _AttachmentBytesCacheCleanupTask(this._cache);

  final AttachmentBytesCache _cache;

  @override
  String get debugLabel => 'AttachmentBytesCache.clear';

  @override
  Future<void> clear() async {
    _cache.clear();
  }
}
