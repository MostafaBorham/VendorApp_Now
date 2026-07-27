import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';

import '../../domain/models/support_ticket.dart';
import '../pages/ticket_chat_screen.dart';
import '../providers/support_tickets_provider.dart';

class SupportTicketsFlowCoordinator {
  const SupportTicketsFlowCoordinator({required this.navigator});

  final AppNavigator navigator;

  Future<void> openTicketChat(
    BuildContext context,
    WidgetRef ref, {
    SupportTicket? ticket,
  }) async {
    await navigator.pushPage(
      context,
      (_) => TicketChatScreen(ticket: ticket),
    );
    if (!context.mounted) {
      return;
    }

    await ref.read(supportTicketsProvider.notifier).refresh();
  }
}
