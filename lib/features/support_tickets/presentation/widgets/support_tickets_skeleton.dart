import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../domain/models/support_ticket.dart';
import 'support_ticket_card.dart';

/// Shown while the ticket list's first fetch is in flight — the real
/// [SupportTicketCard] filled with placeholder content and shaded by
/// [Skeletonizer], mirroring "My Submissions"'/"Orders Log"'s loading state.
class SupportTicketsSkeleton extends StatelessWidget {
  const SupportTicketsSkeleton({super.key});

  static const int _itemCount = 5;

  static const SupportTicket _placeholder = SupportTicket(
    id: 0,
    number: '00000',
    preview: 'Sample ticket preview text used only for the loading skeleton.',
  );

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: _itemCount,
        separatorBuilder: (_, _) =>
            const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
        itemBuilder: (_, _) => SupportTicketCard(
          ticket: _placeholder,
          onTap: () {},
        ),
      ),
    );
  }
}
