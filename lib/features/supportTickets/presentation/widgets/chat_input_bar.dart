import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:svg_flutter/svg.dart';

import 'ticket_chat_provider.dart';

/// Section: the bottom message-composer.
///
/// A rounded input plus a green send button. Reads its controller and the chat
/// notifier from Riverpod, so it remains a [ConsumerWidget] — sending appends a
/// vendor bubble and clears the field.
class ChatInputBar extends ConsumerWidget {
  const ChatInputBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(chatInputControllerProvider);

    Future<void> send() async {
      final text = controller.text;
      if (text.trim().isEmpty) return;
      final result = await ref.read(ticketChatProvider.notifier).sendFromMe(text);
      if (!result.isSuccess) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(context.translate.supportTicketsSendFailed)),
          );
        return;
      }
      controller.clear();
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
        child: Row(
          children: [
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
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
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
            _SendButton(onTap: () => send()),
          ],
        ),
      ),
    );
  }
}

/// Green gradient circle with a send glyph (placeholder icon).
class _SendButton extends StatelessWidget {
  const _SendButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SvgPicture.asset(AppSvgIcons.sendMessageIcon),
    );
  }
}
