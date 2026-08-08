import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';

import '../../domain/entities/support_ticket.dart';
import '../screens/create_ticket_screen.dart';
import '../screens/ticket_chat_screen.dart';
import '../controllers/support_tickets_controller.dart';

class SupportTicketsFlowCoordinator {
  const SupportTicketsFlowCoordinator({required this.navigator});

  final AppNavigator navigator;

  Future<void> openTicketChat(
    BuildContext context,
    WidgetRef ref, {
    required SupportTicket ticket,
  }) async {
    await navigator.pushPage(context, (_) => TicketChatScreen(ticket: ticket));
    if (!context.mounted) {
      return;
    }

    await ref.read(supportTicketsProvider.notifier).refresh();
  }

  /// Opens the "new ticket" form. On success the form pops with the ticket it
  /// created, and we hand straight over to its conversation.
  Future<void> openCreateTicket(BuildContext context, WidgetRef ref) async {
    final created = await navigator.pushPage<SupportTicket>(
      context,
      (_) => const CreateTicketScreen(),
    );
    if (!context.mounted) {
      return;
    }

    if (created != null) {
      await openTicketChat(context, ref, ticket: created);
      return;
    }

    await ref.read(supportTicketsProvider.notifier).refresh();
  }
}
