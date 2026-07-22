import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'support_ticket_model.dart';

/// Who sent a chat message.
enum ChatSender {
  /// The vendor (the current user) — green bubble on the left.
  me,

  /// The support agent — bordered white bubble on the right with an avatar.
  support,
}

/// A single message in a support-ticket conversation.
class ChatMessage {
  const ChatMessage({required this.text, required this.sender});

  final String text;
  final ChatSender sender;
}

/// Canned support/vendor exchange appended after a known ticket's own
/// opening message — placeholder content until this is wired to a real
/// backend. There is a real, permissioned Support Tickets API for listing,
/// creating and viewing tickets, but no vendor-facing reply endpoint yet, so
/// even a wired-up chat couldn't send real replies today.
const List<ChatMessage> _cannedFollowUp = [
  ChatMessage(
    sender: ChatSender.support,
    text:
        'Please Provide Us With The Order Number And What Issue You Are Facing '
        'In Preparing It.',
  ),
  ChatMessage(
    sender: ChatSender.me,
    text:
        'There Has Been A Sudden Shortage Of Essential Ingredients For The Meal '
        'Due To High Order Volume, And I Cannot Complete Its Preparation As '
        'Required.',
  ),
  ChatMessage(
    sender: ChatSender.support,
    text:
        'Alright, Please Contact The Customer Through The System To Offer An '
        'Alternative, Or We Can Cancel The Order And Return It To The Waiting '
        "Status To Avoid Disputes According To The Platform's Policy.",
  ),
];

/// Builds the seed conversation for [ticket] — `null` means a brand-new
/// ticket with no history yet, so it starts empty rather than reusing
/// another ticket's canned exchange.
List<ChatMessage> seedConversationFor(SupportTicket? ticket) {
  if (ticket == null) return const [];
  return [
    ChatMessage(sender: ChatSender.me, text: ticket.preview),
    ..._cannedFollowUp,
  ];
}

/// Holds the live conversation for whichever ticket is currently open.
/// [TicketChatScreen] scopes a fresh instance per visit (via a nested
/// [ProviderScope] override seeded from [seedConversationFor]), so switching
/// between tickets never mixes their messages up and each visit starts
/// fresh from that ticket's own seed.
class TicketChatNotifier extends Notifier<List<ChatMessage>> {
  TicketChatNotifier([this._seed = const []]);

  final List<ChatMessage> _seed;

  @override
  List<ChatMessage> build() => _seed;

  void sendFromMe(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    state = [...state, ChatMessage(text: trimmed, sender: ChatSender.me)];
  }
}

final ticketChatProvider =
    NotifierProvider.autoDispose<TicketChatNotifier, List<ChatMessage>>(
      TicketChatNotifier.new,
    );

/// Owns the message-input controller so the input bar stays a [ConsumerWidget]
/// (no [StatefulWidget]); disposed automatically with the screen.
final chatInputControllerProvider = Provider.autoDispose<TextEditingController>(
  (ref) {
    final controller = TextEditingController();
    ref.onDispose(controller.dispose);
    return controller;
  },
);
