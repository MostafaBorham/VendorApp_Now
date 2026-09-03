import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/di/network_providers.dart';
import 'package:nowdelivery_vendor_app/core/di/session_providers.dart';

import '../data/repositories/vendor_support_tickets_repository_impl.dart';
import '../domain/usecases/support_tickets_use_cases.dart';

final vendorSupportTicketsRepositoryProvider =
    Provider<VendorSupportTicketsRepositoryImpl>((ref) {
      // Passing the shared [httpClientProvider] (the LoggingHttpClient) here is
      // what routes support-ticket traffic through the terminal logger. Without
      // it the repository falls back to a plain http.Client() and its requests —
      // like the support tickets list — never print. Every other feature wires
      // this the same way.
      final repository = VendorSupportTicketsRepositoryImpl(
        client: ref.watch(httpClientProvider),
        localStorage: ref.watch(sessionStoreProvider),
        onSessionExpired: ref
            .watch(appSessionCoordinatorProvider)
            .handleSessionExpired,
      );
      ref.onDispose(repository.dispose);
      return repository;
    });

final listSupportTicketsUseCaseProvider = Provider<ListSupportTicketsUseCase>((
  ref,
) {
  return ListSupportTicketsUseCase(
    ref.watch(vendorSupportTicketsRepositoryProvider),
  );
});

final showSupportTicketUseCaseProvider = Provider<ShowSupportTicketUseCase>((
  ref,
) {
  return ShowSupportTicketUseCase(
    ref.watch(vendorSupportTicketsRepositoryProvider),
  );
});

final createSupportTicketUseCaseProvider = Provider<CreateSupportTicketUseCase>(
  (ref) {
    return CreateSupportTicketUseCase(
      ref.watch(vendorSupportTicketsRepositoryProvider),
    );
  },
);

final replySupportTicketUseCaseProvider = Provider<ReplySupportTicketUseCase>((
  ref,
) {
  return ReplySupportTicketUseCase(
    ref.watch(vendorSupportTicketsRepositoryProvider),
  );
});

final downloadSupportTicketAttachmentUseCaseProvider =
    Provider<DownloadSupportTicketAttachmentUseCase>((ref) {
      return DownloadSupportTicketAttachmentUseCase(
        ref.watch(vendorSupportTicketsRepositoryProvider),
      );
    });
