import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';

import 'attachment_picker.dart';
import 'composer_action_buttons.dart';
import 'pending_attachment_preview.dart';
import 'ticket_category_picker.dart';
import 'ticket_chat_provider.dart';

/// Section: the bottom message-composer.
///
/// A rounded input plus a green send button, with an optional attach button
/// and category picker shown only while composing a brand-new ticket (the
/// backend only accepts attachments/a category at creation time, never on a
/// reply). Once the ticket is closed the whole composer is replaced with a
/// read-only notice.
///
/// The attach flow itself lives in [pickAttachment] (`attachment_picker.dart`)
/// and the composer's buttons/attachment strip are their own widgets — this
/// file only owns the layout and the send action.
class ChatInputBar extends ConsumerWidget {
  const ChatInputBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(chatInputControllerProvider);
    final chatState = ref.watch(ticketChatProvider);
    final pendingAttachments = ref.watch(pendingAttachmentsProvider);
    final isPickingAttachment = ref.watch(isPickingAttachmentProvider);
    final isSending = ref.watch(isSendingProvider);
    final selectedCategory = ref.watch(selectedTicketCategoryProvider);

    Future<void> send() async {
      if (ref.read(isSendingProvider)) return;

      // The backend always requires description/reply text — never
      // attachments alone (`StoreVendorSupportTicketRequest`/
      // `StoreVendorSupportTicketReplyRequest` both mark it `required`).
      // Allowing a text-less send here would just reach `sendFromMe`'s own
      // (correct) rejection, tapping send with no visible feedback at all.
      final text = controller.text;
      if (text.trim().isEmpty) return;

      final attachments = ref.read(pendingAttachmentsProvider);

      ref.read(isSendingProvider.notifier).state = true;
      try {
        final result = await ref
            .read(ticketChatProvider.notifier)
            .sendFromMe(
              text,
              attachments: attachments,
              category: ref.read(selectedTicketCategoryProvider),
            );

        if (!context.mounted) return;

        if (!result.isSuccess) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  result.errorMessage?.trim().isNotEmpty == true
                      ? result.errorMessage!
                      : context.translate.supportTicketsSendFailed,
                ),
              ),
            );
          return;
        }
        controller.clear();
        ref.read(pendingAttachmentsProvider.notifier).state = const [];
      } finally {
        if (context.mounted) {
          ref.read(isSendingProvider.notifier).state = false;
        }
      }
    }

    if (chatState.isClosed) {
      return SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.lock_outline,
                size: 18,
                color: AppColors.neutral500,
              ),
              const Gap(8),
              Expanded(
                child: Text(
                  context.translate.ticketClosedNotice,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.neutral600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (chatState.canAttach) ...[
              TicketCategoryPicker(
                selected: selectedCategory,
                onSelected: (category) =>
                    ref.read(selectedTicketCategoryProvider.notifier).state =
                        category,
              ),
              const Gap(10),
            ],
            if (pendingAttachments.isNotEmpty) ...[
              PendingAttachmentsPreview(
                attachments: pendingAttachments,
                onRemoveAt: (index) {
                  final updated = [...pendingAttachments]..removeAt(index);
                  ref.read(pendingAttachmentsProvider.notifier).state = updated;
                },
              ),
              const Gap(8),
            ],
            Row(
              children: [
                if (chatState.canAttach) ...[
                  ChatAttachButton(
                    isLoading: isPickingAttachment,
                    onTap: () => pickAttachment(context, ref),
                  ),
                  const Gap(10),
                ],
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.neutral200),
                    ),
                    child: TextField(
                      controller: controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => send(),
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                      cursorColor: AppColors.primaryGreen,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.neutral1000,
                      ),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                        border: InputBorder.none,
                        hintText: context.translate.helpWriteMessageHint,
                        hintStyle: const TextStyle(
                          fontSize: 14,
                          color: AppColors.neutral400,
                        ),
                      ),
                    ),
                  ),
                ),
                const Gap(10),
                // Rebuilds on every keystroke (via the controller directly,
                // not a provider watch) purely to grey out the send button
                // while the text field is empty — sending has always
                // required text, this just makes that visible up front
                // instead of the tap silently doing nothing.
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, _) => ChatSendButton(
                    isSending: isSending,
                    isEnabled: value.text.trim().isNotEmpty,
                    onTap: () => send(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
