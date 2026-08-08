import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/vendor_support_tickets_repository_impl.dart';
import '../domain/usecases/support_tickets_use_cases.dart';

final vendorSupportTicketsRepositoryProvider =
    Provider<VendorSupportTicketsRepositoryImpl>((ref) {
      final repository = VendorSupportTicketsRepositoryImpl();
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
