import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/action_toast.dart';

import 'attachment_picker.dart';
import 'composer_action_buttons.dart';
import 'pending_attachment_preview.dart';
import 'ticket_category_picker.dart';
import 'ticket_chat_provider.dart';

class ChatInputBar extends ConsumerWidget {
  const ChatInputBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final composer = ref.watch(ticketChatComposerProvider);
    final composerController = ref.read(ticketChatComposerProvider.notifier);
    final controller = composerController.inputController;
    final isClosed = ref.watch(
      ticketChatProvider.select((state) => state.isClosed),
    );
    final canAttach = ref.watch(
      ticketChatProvider.select((state) => state.canAttach),
    );
    final pendingAttachments = composer.pendingAttachments;
    final isPickingAttachment = composer.isPickingAttachment;
    final isSending = composer.isSending;
    final selectedCategory = composer.selectedCategory;

    Future<void> send() async {
      if (ref.read(ticketChatComposerProvider).isSending) return;
      final text = controller.text;
      if (text.trim().isEmpty) return;

      final attachments = ref
          .read(ticketChatComposerProvider)
          .pendingAttachments;

      composerController.setIsSending(true);
      try {
        final result = await ref
            .read(ticketChatProvider.notifier)
            .sendFromMe(
              text,
              attachments: attachments,
              category: ref.read(ticketChatComposerProvider).selectedCategory,
            );

        if (!context.mounted) return;

        if (!result.isSuccess) {
          ActionToast.show(
            context,
            result.errorMessage?.trim().isNotEmpty == true
                ? result.errorMessage!
                : context.translate.supportTicketsSendFailed,
          );
          return;
        }
        composerController.clearComposer();
      } finally {
        if (context.mounted) {
          composerController.setIsSending(false);
        }
      }
    }

    if (isClosed) {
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
            if (canAttach) ...[
              TicketCategoryPicker(
                selected: selectedCategory,
                onSelected: composerController.selectCategory,
              ),
              const Gap(10),
            ],
            if (pendingAttachments.isNotEmpty) ...[
              PendingAttachmentsPreview(
                attachments: pendingAttachments,
                onRemoveAt: composerController.removePendingAttachmentAt,
              ),
              const Gap(8),
            ],
            Row(
              children: [
                if (canAttach) ...[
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
