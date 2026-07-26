import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/services/local_storage.dart';
import 'package:nowdelivery_vendor_app/core/session/app_session_coordinator.dart';
import 'package:nowdelivery_vendor_app/core/session/session_cleanup_service.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/contracts/vendor_session_store.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/local/support_ticket_seen_store.dart';

final sessionStoreProvider = Provider<VendorSessionStore>((ref) {
  return LocalStorageService();
});

final supportTicketSeenStoreProvider = Provider<SupportTicketSeenStore>((ref) {
  return const SupportTicketSeenStore();
});

final cacheManagerProvider = Provider<DefaultCacheManager>((ref) {
  return DefaultCacheManager();
});

final sessionCleanupServiceProvider = Provider<SessionCleanupService>((ref) {
  return SessionCleanupService(
    sessionStore: ref.watch(sessionStoreProvider),
    supportTicketSeenStore: ref.watch(supportTicketSeenStoreProvider),
    cacheManager: ref.watch(cacheManagerProvider),
  );
});

final appSessionCoordinatorProvider = Provider<AppSessionCoordinator>((ref) {
  return AppSessionCoordinator(
    cleanupService: ref.watch(sessionCleanupServiceProvider),
  );
});
