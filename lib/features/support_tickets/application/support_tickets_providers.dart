import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/vendor_support_tickets_repository.dart';
import '../domain/usecases/support_tickets_use_cases.dart';
import 'support_tickets_service.dart';

final vendorSupportTicketsRepositoryProvider =
    Provider<VendorSupportTicketsRepository>((ref) {
      final repository = VendorSupportTicketsRepository();
      ref.onDispose(repository.dispose);
      return repository;
    });

final supportTicketsServiceProvider = Provider<SupportTicketsService>((ref) {
  return SupportTicketsService(
    ref.watch(vendorSupportTicketsRepositoryProvider),
  );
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
