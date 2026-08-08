import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import '../widgets/chat_input_bar.dart';
import '../widgets/chat_message_list.dart';
import '../controllers/ticket_chat_provider.dart';
import '../widgets/ticket_status_chip.dart';
import '../../domain/entities/support_ticket.dart';

class TicketChatScreen extends StatelessWidget {
  const TicketChatScreen({super.key, required this.ticket});

  final SupportTicket ticket;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        ticketChatProvider.overrideWith(() => TicketChatNotifier(ticket)),
        ticketChatComposerProvider.overrideWith(
          TicketChatComposerController.new,
        ),
      ],
      child: Scaffold(
        appBar: CommonAppBarWithBackButton(
          title: context.translate.ticketNumber(ticket.number),
          trailing: const _HeaderStatusChip(),
        ),
        backgroundColor: AppColors.neutral100,
        body: const Column(
          children: [
            Expanded(child: ChatMessageList()),
            ChatInputBar(),
          ],
        ),
      ),
    );
  }
}

/// The ticket's status, shown on the green header the way the design does —
/// it changes as the conversation is polled, so it watches the chat state
/// rather than the ticket the screen was opened with.
class _HeaderStatusChip extends ConsumerWidget {
  const _HeaderStatusChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(
      ticketChatProvider.select((state) => state.status),
    );
    return TicketStatusChip(status: status, onHeader: true);
  }
}
