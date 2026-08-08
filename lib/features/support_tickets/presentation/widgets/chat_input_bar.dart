import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_toast.dart';

import 'composer_action_buttons.dart';
import '../controllers/ticket_chat_provider.dart';

/// The reply composer pinned to the bottom of the conversation: a bordered
/// text field with the round send button on the end edge, on the design's
/// raised white plate.
class ChatInputBar extends ConsumerWidget {
  const ChatInputBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSending = ref.watch(ticketChatComposerProvider);
    final composerController = ref.read(ticketChatComposerProvider.notifier);
    final controller = composerController.inputController;
    final isClosed = ref.watch(
      ticketChatProvider.select((state) => state.isClosed),
    );

    Future<void> send() async {
      if (ref.read(ticketChatComposerProvider)) return;
      final text = controller.text;
      if (text.trim().isEmpty) return;

      composerController.setIsSending(true);
      try {
        final result = await ref
            .read(ticketChatProvider.notifier)
            .sendFromMe(text);

        if (!context.mounted) return;

        if (!result.isSuccess) {
          AppToast.showError(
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
      return _ComposerPlate(
        child: Container(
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

    return _ComposerPlate(
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.neutral400),
              ),
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => send(),
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                cursorColor: AppColors.primary500Main,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.neutral1200,
                ),
                decoration: InputDecoration(
                  isCollapsed: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  border: InputBorder.none,
                  hintText: context.translate.helpWriteMessageHint,
                  hintStyle: const TextStyle(
                    fontSize: 16,
                    // The design's neutral300 is ~1.6:1 against white — too
                    // faint for a placeholder to be readable.
                    color: AppColors.neutral400,
                  ),
                ),
              ),
            ),
          ),
          const Gap(12),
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
    );
  }
}

/// The raised white plate the composer sits on, rounded at the top and lifted
/// off the conversation with the design's soft shadow.
class _ComposerPlate extends StatelessWidget {
  const _ComposerPlate({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A030303),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
          child: child,
        ),
      ),
    );
  }
}
