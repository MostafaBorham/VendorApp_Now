import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../widgets/chat_input_bar.dart';
import '../widgets/chat_message_list.dart';
import '../widgets/ticket_category_picker.dart' show ticketCategoryLabel;
import '../widgets/ticket_chat_provider.dart';
import '../widgets/ticket_status_chip.dart';
import '../../domain/models/support_ticket.dart';
import '../../domain/models/support_ticket_category.dart';

/// A support-ticket conversation: a scrollable message thread with a composer
/// pinned to the bottom. Reuses the branded back-button header.
///
/// [ticket] is null when starting a brand-new ticket (no history yet);
/// otherwise its own preview seeds the conversation, via a nested
/// [ProviderScope] override, so each ticket keeps its own messages instead
/// of every ticket sharing one static seed.
///
/// Every composer-scoped UI provider is overridden here explicitly — not
/// just [ticketChatProvider] — so a screen visit is a single, self-contained
/// unit: nothing about picked-but-unsent attachments, the chosen category, or
/// an in-flight send can leak into whatever the vendor opens next, even if
/// navigation ever changes to keep more than one chat screen alive at once.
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
        pendingAttachmentsProvider.overrideWith((ref) => const []),
        isPickingAttachmentProvider.overrideWith((ref) => false),
        isSendingProvider.overrideWith((ref) => false),
        selectedTicketCategoryProvider.overrideWith(
          (ref) => SupportTicketCategory.other,
        ),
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
/// visible for the whole conversation — not only after a failed reply. Also
/// carries the manual refresh affordance: the conversation already polls
/// every [ticketChatPollInterval] in the background, but a `reverse: true`
/// message list makes a pull-to-refresh gesture ambiguous (the "start" of a
/// reversed scroll view is visually the bottom, where the newest message
/// already is), so a plain button is the clearer, more honest control here.
class _TicketStatusBar extends ConsumerStatefulWidget {
  const _TicketStatusBar();

  @override
  ConsumerState<_TicketStatusBar> createState() => _TicketStatusBarState();
}

class _TicketStatusBarState extends ConsumerState<_TicketStatusBar> {
  bool _isRefreshing = false;

  Future<void> _refresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    try {
      await ref.read(ticketChatProvider.notifier).refresh();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(context.translate.ticketRefreshFailedMessage),
            ),
          );
      }
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(ticketChatProvider);
    if (!chatState.hasTicket) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.neutral200)),
      ),
      child: Row(
        children: [
          TicketStatusChip(status: chatState.status),
          const SizedBox(width: 8),
          Flexible(
            child: CommonText(
              ticketCategoryLabel(context, chatState.category),
              fontSize: 11,
              weight: FontWeight.w600,
              color: AppColors.neutral500,
              maxlines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: _isRefreshing ? null : _refresh,
            icon: _isRefreshing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.neutral500,
                      ),
                    ),
                  )
                : const Icon(
                    Icons.refresh,
                    size: 20,
                    color: AppColors.neutral500,
                  ),
          ),
        ],
      ),
    );
  }
}
