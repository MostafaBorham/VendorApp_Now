import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';

import '../../../suggestions_complaints/domain/models/support_ticket.dart';
import '../providers/support_tickets_provider.dart';
import '../widgets/support_ticket_card.dart';
import 'ticket_chat_screen.dart';

/// Lists the vendor's support tickets and offers a "Create New Ticket" action.
class SupportTicketsScreen extends ConsumerStatefulWidget {
  const SupportTicketsScreen({super.key});

  /// [ticket] is null for "Create New Ticket" — a brand-new conversation
  /// with no history yet, as opposed to reopening an existing one.
  Future<void> _openTicket(
    BuildContext context,
    WidgetRef ref,
    SupportTicket? ticket,
  ) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => TicketChatScreen(ticket: ticket)));
    ref.invalidate(supportTicketsProvider);
  }

  @override
  ConsumerState<SupportTicketsScreen> createState() =>
      _SupportTicketsScreenState();
}

class _SupportTicketsScreenState extends ConsumerState<SupportTicketsScreen> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(supportTicketsProvider, (previous, next) {
      if (next.hasError) {
        final message = context.translate.supportTicketsLoadFailed;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ticketsValue = ref.watch(supportTicketsProvider);
    final tickets = ticketsValue.value ?? const <SupportTicket>[];

    return Scaffold(
      appBar: CommonAppBarWithBackButton(
        title: context.translate.helpSupportTicketsTitle,
      ),
      backgroundColor: AppColors.white,
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: tickets.length,
        separatorBuilder: (_, _) =>
            const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
        itemBuilder: (_, index) {
          final ticket = tickets[index];
          return SupportTicketCard(
            ticket: ticket,
            onTap: () => widget._openTicket(context, ref, ticket),
          );
        },
      ),
      persistentFooterButtons: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: PrimaryActionButton(
            label: context.translate.ticketCreateNew,
            isEnabled: true,
            height: 56,
            borderRadius: 12,
            fontWeight: FontWeight.w700,
            onPressed: () => widget._openTicket(context, ref, null),
          ),
        ),
      ],
    );
  }
}
