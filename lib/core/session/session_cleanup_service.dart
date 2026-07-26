// ignore_for_file: prefer_initializing_formals

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/contracts/vendor_session_store.dart';
import 'package:nowdelivery_vendor_app/features/products/data/repositories/vendor_products_repository.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/local/support_ticket_seen_store.dart';

class SessionCleanupService {
  const SessionCleanupService({
    required VendorSessionStore sessionStore,
    required SupportTicketSeenStore supportTicketSeenStore,
    DefaultCacheManager? cacheManager,
  }) : _sessionStore = sessionStore,
       _supportTicketSeenStore = supportTicketSeenStore,
       _cacheManager = cacheManager;

  final VendorSessionStore _sessionStore;
  final SupportTicketSeenStore _supportTicketSeenStore;
  final DefaultCacheManager? _cacheManager;

  Future<void> clear() async {
    await _sessionStore.deleteDashboardSession();
    VendorProductsRepository.invalidateCache();

    try {
      await _supportTicketSeenStore.clearAll();
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'SessionCleanupService.clear: SupportTicketSeenStore',
      );
    }

    try {
      await (_cacheManager ?? DefaultCacheManager()).emptyCache();
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'SessionCleanupService.clear: DefaultCacheManager',
      );
    }
  }
}
