import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import 'package:nowdelivery_vendor_app/features/more/presentation/widgets/help/chat_input_bar.dart';
import 'package:nowdelivery_vendor_app/features/more/presentation/widgets/help/chat_message_list.dart';

/// A support-ticket conversation: a scrollable message thread with a composer
/// pinned to the bottom. Reuses the branded back-button header.
class TicketChatScreen extends StatelessWidget {
  const TicketChatScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBarWithBackButton(title: title),
      backgroundColor: AppColors.white,
      body: const Column(
        children: [
          Expanded(child: ChatMessageList()),
          ChatInputBar(),
        ],
      ),
    );
  }
}
