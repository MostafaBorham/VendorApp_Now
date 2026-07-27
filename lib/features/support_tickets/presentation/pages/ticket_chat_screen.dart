import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/action_toast.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import '../widgets/chat_input_bar.dart';
import '../widgets/chat_message_list.dart';
import '../widgets/ticket_category_picker.dart' show ticketCategoryLabel;
import '../widgets/ticket_chat_provider.dart';
import '../widgets/ticket_status_chip.dart';
import '../../domain/models/support_ticket.dart';
import '../providers/ui/support_tickets_ui_providers.dart';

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
        ticketChatComposerProvider.overrideWith(
          TicketChatComposerController.new,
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

class _TicketStatusBar extends ConsumerWidget {
  const _TicketStatusBar();

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(ticketChatRefreshControllerProvider);
    if (controller.value) {
      return;
    }
    controller.value = true;
    try {
      await ref.read(ticketChatProvider.notifier).refresh();
    } catch (_) {
      if (context.mounted) {
        ActionToast.show(context, context.translate.ticketRefreshFailedMessage);
      }
    } finally {
      if (context.mounted) {
        controller.value = false;
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatState = ref.watch(ticketChatProvider);
    final refreshController = ref.watch(ticketChatRefreshControllerProvider);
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
          ValueListenableBuilder<bool>(
            valueListenable: refreshController,
            builder: (context, isRefreshing, _) => IconButton(
              onPressed: isRefreshing ? null : () => _refresh(context, ref),
              icon: isRefreshing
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
          ),
        ],
      ),
    );
  }
}
