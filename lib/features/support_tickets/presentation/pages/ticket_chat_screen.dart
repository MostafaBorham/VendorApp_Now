import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import '../widgets/chat_input_bar.dart';
import '../widgets/chat_message_list.dart';
import '../widgets/ticket_chat_provider.dart';
import '../widgets/ticket_status_chip.dart';
import '../../domain/models/support_ticket.dart';

/// A support-ticket conversation: a scrollable message thread with a composer
/// pinned to the bottom. Reuses the branded back-button header.
///
/// [ticket] is null when starting a brand-new ticket (no history yet);
/// otherwise its own preview seeds the conversation, via a nested
/// [ProviderScope] override, so each ticket keeps its own messages instead
/// of every ticket sharing one static seed.
class TicketChatScreen extends StatelessWidget {
  const TicketChatScreen({super.key, this.ticket});

  final SupportTicket? ticket;

  @override
  Widget build(BuildContext context) {
    final title = ticket != null
        ? context.translate.ticketNumber(ticket!.number)
        : context.translate.ticketNew;

    return ProviderScope(
      overrides: [
        ticketChatProvider.overrideWith(() => TicketChatNotifier(ticket)),
      ],
      child: Scaffold(
        appBar: CommonAppBarWithBackButton(title: title),
        backgroundColor: AppColors.white,
        body: const Column(
          children: [
            _TicketStatusBar(),
            Expanded(child: ChatMessageList()),
            ChatInputBar(),
          ],
        ),
      ),
    );
  }
}

/// Slim status strip shown once the ticket exists, so its workflow status is
/// visible for the whole conversation — not only after a failed reply.
class _TicketStatusBar extends ConsumerWidget {
  const _TicketStatusBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatState = ref.watch(ticketChatProvider);
    if (!chatState.hasTicket) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.neutral200)),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: TicketStatusChip(status: chatState.status),
      ),
    );
  }
}
