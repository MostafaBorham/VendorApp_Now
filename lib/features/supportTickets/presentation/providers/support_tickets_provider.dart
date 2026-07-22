import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/vendor_support_tickets_repository.dart';
import '../../../suggestions_complaints/domain/models/support_ticket.dart';

final vendorSupportTicketsRepositoryProvider =
    Provider.autoDispose<VendorSupportTicketsRepository>((ref) {
      final repository = VendorSupportTicketsRepository();
      ref.onDispose(repository.dispose);
      return repository;
    });

final supportTicketsProvider = FutureProvider.autoDispose<List<SupportTicket>>((
  ref,
) {
  return ref.read(vendorSupportTicketsRepositoryProvider).list();
});
