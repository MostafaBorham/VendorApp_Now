import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';

import 'package:nowdelivery_vendor_app/features/more/presentation/widgets/help/support_ticket_card.dart';
import 'package:nowdelivery_vendor_app/features/more/presentation/widgets/help/support_ticket_model.dart';
import 'ticket_chat_screen.dart';

/// Lists the vendor's support tickets and offers a "Create New Ticket" action.
class SupportTicketsScreen extends StatelessWidget {
  const SupportTicketsScreen({super.key});

  void _openTicket(BuildContext context, String title) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => TicketChatScreen(title: title)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBarWithBackButton(
        title: context.translate.helpSupportTicketsTitle,
      ),
      backgroundColor: AppColors.white,
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: supportTicketsSample.length,
        separatorBuilder: (_, _) =>
            const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
        itemBuilder: (_, index) {
          final ticket = supportTicketsSample[index];
          return SupportTicketCard(
            ticket: ticket,
            onTap: () => _openTicket(
              context,
              context.translate.ticketNumber(ticket.number),
            ),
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
            onPressed: () => _openTicket(context, context.translate.ticketNew),
          ),
        ),
      ],
    );
  }
}
